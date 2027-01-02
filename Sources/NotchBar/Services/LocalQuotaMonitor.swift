import Foundation

/// One local quota window read from ~/Library/Application Support/NotchBar/quotas/*.json
/// (unified to "used %" so it matches NotchBar's native limit gauges).
struct LocalQuotaItem: Equatable, Identifiable {
    enum Provider: String, Equatable, CaseIterable {
        case gemini
        case claude
        case muse

        var displayName: String {
            switch self {
            case .gemini: return "Gemini"
            case .claude: return "Claude"
            case .muse: return "Muse"
            }
        }

        var shortTag: String {
            switch self {
            case .gemini: return "G"
            case .claude: return "C"
            case .muse: return "M"
            }
        }
    }

    enum WindowKind: String, Equatable {
        case fiveHour
        case weekly
        case other

        var label: String {
            switch self {
            case .fiveHour: return "5h"
            case .weekly: return L10n.Usage.windowWeek
            case .other: return L10n.Usage.windowDefault
            }
        }
    }

    let id: String
    let provider: Provider
    let windowKind: WindowKind
    let usedPercent: Double   // 0...100
    let resetAt: Date?
    let resetText: String?
    let plan: String?

    var windowLabel: String { windowKind.label }

    /// Compact reset label for the expanded quota bar:
    /// - 5h window: countdown (e.g. "4h 35m" / "4时35分后")
    /// - Weekly / longer window: local date & time (e.g. "12/27 21:11")
    func displayResetText(now: Date = Date()) -> String? {
        if windowKind == .fiveHour {
            if let resetAt, let cd = Self.formatCountdown(to: resetAt, now: now) {
                return cd
            }
            return Self.compactRawReset(resetText, preferClock: false)
        } else {
            if let resetAt, resetAt > now {
                return Self.formatClock(resetAt)
            }
            return Self.compactRawReset(resetText, preferClock: true)
        }
    }

    /// Full reset label for hover tooltips.
    func tooltipResetText(now: Date = Date()) -> String? {
        if let resetAt, resetAt > now {
            let clock = Self.formatClock(resetAt)
            let cd = Self.formatCountdown(to: resetAt, now: now)
            return L10n.Usage.resetsTooltip(clock, cd)
        }
        guard let raw = resetText?.trimmingCharacters(in: .whitespacesAndNewlines), !raw.isEmpty else {
            return nil
        }
        return raw
    }

    static func formatCountdown(to target: Date, now: Date) -> String? {
        let interval = target.timeIntervalSince(now)
        guard interval.isFinite, interval > 0, interval < Double(Int.max) else { return nil }
        let seconds = Int(interval)
        let hours = seconds / 3600
        let minutes = (seconds % 3600) / 60
        if hours >= 24 {
            return L10n.Usage.resetsInDaysHours(hours / 24, hours % 24)
        }
        if hours > 0 {
            return L10n.Usage.resetsInHoursMinutes(hours, minutes)
        }
        return L10n.Usage.resetsInMinutes(max(1, minutes))
    }

    static func formatClock(_ date: Date) -> String {
        clockFormatter.string(from: date)
    }

    private static let clockFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "M/d HH:mm"
        return f
    }()

    private static func compactRawReset(_ raw: String?, preferClock: Bool) -> String? {
        guard var s = raw?.trimmingCharacters(in: .whitespacesAndNewlines), !s.isEmpty else {
            return nil
        }
        for suffix in ["重置", "刷新", "reset", "resets"] {
            if s.lowercased().hasSuffix(suffix) {
                s = String(s.dropLast(suffix.count)).trimmingCharacters(in: .whitespacesAndNewlines)
            }
        }
        if preferClock, let regex = try? NSRegularExpression(pattern: #"(\d{1,2})月(\d{1,2})日"#) {
            let range = NSRange(s.startIndex..<s.endIndex, in: s)
            s = regex.stringByReplacingMatches(in: s, range: range, withTemplate: "$1/$2")
        }
        return s.isEmpty ? nil : s
    }
}

/// Compact badge rendered on the right edge of the collapsed notch when local quotas exist.
struct CompactQuotaBadge: Equatable, Identifiable {
    let id: String
    let tag: String           // "G", "C", "M"
    let usedPercent: Double   // 0...100 (highest used% across windows for this provider)
    let helpText: String
}

/// Purely local, file-watched quota reader for optional Antigravity and Muse JSON files under:
/// `~/Library/Application Support/NotchBar/quotas/`
/// - `antigravity.json` (Gemini 5h/weekly and Claude 5h/weekly)
/// - `muse.json` (Muse usage limits)
/// Zero network requests, zero background polling while idle, silently hidden when no files exist.
final class LocalQuotaMonitor: ObservableObject {
    @Published private(set) var items: [LocalQuotaItem] = []

    let directoryURL: URL
    private let queue = DispatchQueue(label: "notchbar.localquota", qos: .utility)
    private let queueKey = DispatchSpecificKey<UInt8>()
    private struct Watch {
        let source: DispatchSourceFileSystemObject
        let inode: UInt64
        let path: String
    }
    private var dirWatch: Watch?
    private var parentWatch: Watch?
    private var fileWatches: [String: Watch] = [:]
    private static let maxQuotaFileSize = 1_000_000
    private static let quotaFiles = ["antigravity.json", "muse.json"]

    init(directoryURL: URL? = nil, watch: Bool = true) {
        self.directoryURL = directoryURL ?? Self.defaultDirectoryURL()
        self.items = Self.loadAll(in: self.directoryURL)
        queue.setSpecific(key: queueKey, value: 1)
        if watch {
            queue.async { [weak self] in self?.refreshWatchers() }
        }
    }

    deinit {
        if DispatchQueue.getSpecific(key: queueKey) != nil {
            cancelWatchers()
        } else {
            queue.sync { self.cancelWatchers() }
        }
    }

    private func cancelWatchers() {
        dirWatch?.source.cancel()
        dirWatch = nil
        parentWatch?.source.cancel()
        parentWatch = nil
        for w in fileWatches.values { w.source.cancel() }
        fileWatches.removeAll()
    }

    static func defaultDirectoryURL() -> URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Application Support")
        return base
            .appendingPathComponent("NotchBar", isDirectory: true)
            .appendingPathComponent("quotas", isDirectory: true)
    }

    /// Reloads local quota JSON files and attaches the directory watcher if the directory was created later.
    func reload() {
        queue.async { [weak self] in
            guard let self else { return }
            self.refreshWatchers()
            self.loadAndPublish()
        }
    }

    /// Synchronous reload intended for tests.
    func reloadSync(now: Date = Date()) {
        items = Self.loadAll(in: directoryURL, now: now)
    }

    /// Watches the parent folder for the quotas folder appearing, disappearing, or being replaced,
    /// the quotas folder itself for file entry changes, and each quota file's inode for in-place
    /// edits. Watching the parent permanently makes re-arming reliable even if the old folder's
    /// kqueue source never reports its own deletion.
    private func refreshWatchers() {
        let dirPath = directoryURL.path
        let parentPath = directoryURL.deletingLastPathComponent().path
        let dirExists = isDirectory(dirPath)

        // Always keep a watch on the parent so a deleted and recreated quotas folder is noticed.
        if let inode = Self.inode(ofPath: parentPath) {
            if parentWatch?.inode != inode || parentWatch?.path != parentPath {
                parentWatch?.source.cancel()
                parentWatch = makeWatch(path: parentPath, inode: inode)
            }
        } else {
            parentWatch?.source.cancel()
            parentWatch = nil
        }

        if dirExists, let inode = Self.inode(ofPath: dirPath) {
            if dirWatch?.inode != inode || dirWatch?.path != dirPath {
                dirWatch?.source.cancel()
                dirWatch = makeWatch(path: dirPath, inode: inode)
            }
        } else {
            dirWatch?.source.cancel()
            dirWatch = nil
        }

        for name in Self.quotaFiles {
            let path = directoryURL.appendingPathComponent(name).path
            let inode = dirExists ? Self.inode(ofPath: path) : nil
            if let existing = fileWatches[name], let inode, existing.inode == inode {
                continue
            }
            fileWatches[name]?.source.cancel()
            fileWatches[name] = nil
            if let inode, let w = makeWatch(path: path, inode: inode) {
                fileWatches[name] = w
            }
        }
    }

    private func isDirectory(_ path: String) -> Bool {
        var isDir: ObjCBool = false
        return FileManager.default.fileExists(atPath: path, isDirectory: &isDir) && isDir.boolValue
    }

    private static func inode(ofPath path: String) -> UInt64? {
        let attrs = try? FileManager.default.attributesOfItem(atPath: path)
        return (attrs?[.systemFileNumber] as? NSNumber)?.uint64Value
    }

    private func makeWatch(path: String, inode: UInt64) -> Watch? {
        let fd = open(path, O_EVTONLY)
        guard fd >= 0 else { return nil }
        let src = DispatchSource.makeFileSystemObjectSource(
            fileDescriptor: fd,
            eventMask: [.write, .rename, .extend, .attrib, .delete],
            queue: queue
        )
        src.setEventHandler { [weak self] in
            guard let self else { return }
            self.refreshWatchers()
            self.loadAndPublish()
        }
        src.setCancelHandler {
            close(fd)
        }
        src.resume()
        return Watch(source: src, inode: inode, path: path)
    }

    private func loadAndPublish(now: Date = Date()) {
        let loaded = Self.loadAll(in: directoryURL, now: now)
        DispatchQueue.main.async {
            if self.items != loaded {
                self.items = loaded
            }
        }
    }

    /// Builds compact collapsed-notch badges grouped by provider.
    func compactBadges(now: Date = Date()) -> [CompactQuotaBadge] {
        var badges: [CompactQuotaBadge] = []
        for provider in LocalQuotaItem.Provider.allCases {
            let group = items.filter { $0.provider == provider }
            guard !group.isEmpty else { continue }
            let peak = group.map(\.usedPercent).max() ?? 0
            let details = group.map { item -> String in
                var s = "\(item.windowLabel) \(L10n.Usage.quotaUsed(Int(item.usedPercent.rounded())))"
                if let r = item.tooltipResetText(now: now), !r.isEmpty {
                    s += " (\(r))"
                }
                return s
            }.joined(separator: " · ")
            badges.append(CompactQuotaBadge(
                id: "local-\(provider.rawValue)",
                tag: provider.shortTag,
                usedPercent: peak,
                helpText: "\(provider.displayName): \(details)"
            ))
        }
        return badges
    }

    // MARK: - Loading & Parsing

    static func loadAll(in directory: URL, now: Date = Date()) -> [LocalQuotaItem] {
        var result: [LocalQuotaItem] = []

        let agURL = directory.appendingPathComponent("antigravity.json")
        if let data = readData(at: agURL) {
            result.append(contentsOf: parseAntigravity(data: data, now: now))
        }

        let museURL = directory.appendingPathComponent("muse.json")
        if let data = readData(at: museURL) {
            result.append(contentsOf: parseMuse(data: data, now: now))
        }

        return result
    }

    /// Reads a quota file only when it is small enough to parse cheaply.
    private static func readData(at url: URL) -> Data? {
        guard let size = (try? url.resourceValues(forKeys: [.fileSizeKey]))?.fileSize,
              size <= maxQuotaFileSize else { return nil }
        return try? Data(contentsOf: url)
    }

    /// Parses `antigravity.json`. Supports both:
    /// 1) Structured format: `{"gemini": {"five_hour": {...}, "week": {...}}, "claude": {...}}`
    /// 2) Flat `quota` bucket format: `{"quota": {"gemini-5h": {...}, "gemini-weekly": {...}, "3p-5h": {...}, "3p-weekly": {...}}}`
    static func parseAntigravity(data: Data, now: Date = Date()) -> [LocalQuotaItem] {
        guard let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return [] }

        if let quota = root["quota"] as? [String: Any] {
            return parseFlatAntigravity(root: root, quota: quota, now: now)
        }

        var out: [LocalQuotaItem] = []
        let providers: [(key: String, provider: LocalQuotaItem.Provider)] = [
            ("gemini", .gemini),
            ("claude", .claude),
        ]
        let windows: [(keys: [String], kind: LocalQuotaItem.WindowKind, idPart: String)] = [
            (["five_hour", "5h"], .fiveHour, "5h"),
            (["week", "weekly", "seven_day"], .weekly, "week"),
        ]
        let updated = number(root["updated"])

        for (pKey, provider) in providers {
            guard let group = root[pKey] as? [String: Any] else { continue }
            for w in windows {
                guard let wObj = w.keys.compactMap({ group[$0] as? [String: Any] }).first,
                      let used = resolveUsedPercent(from: wObj) else { continue }
                let resetAt = resolveResetDate(from: wObj, updatedEpoch: updated, now: now)
                let resetText = (wObj["reset_text"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
                out.append(LocalQuotaItem(
                    id: "ag-\(pKey)-\(w.idPart)",
                    provider: provider,
                    windowKind: w.kind,
                    usedPercent: used,
                    resetAt: resetAt,
                    resetText: resetText?.isEmpty == true ? nil : resetText,
                    plan: nil
                ))
            }
        }
        return out
    }

    private static func parseFlatAntigravity(
        root: [String: Any],
        quota: [String: Any],
        now: Date
    ) -> [LocalQuotaItem] {
        let updated = number(root["updated"])
        let buckets: [(key: String, provider: LocalQuotaItem.Provider, kind: LocalQuotaItem.WindowKind)] = [
            ("gemini-5h", .gemini, .fiveHour),
            ("gemini-weekly", .gemini, .weekly),
            ("3p-5h", .claude, .fiveHour),
            ("3p-weekly", .claude, .weekly),
            ("claude-5h", .claude, .fiveHour),
            ("claude-weekly", .claude, .weekly),
        ]

        var out: [LocalQuotaItem] = []
        var seen = Set<String>()
        for b in buckets {
            guard let entry = quota[b.key] as? [String: Any],
                  let used = resolveUsedPercent(from: entry) else { continue }
            let dedupKey = "\(b.provider.rawValue)-\(b.kind.rawValue)"
            guard seen.insert(dedupKey).inserted else { continue }
            let resetAt = resolveResetDate(from: entry, updatedEpoch: updated, now: now)
            let resetText = (entry["reset_text"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
            out.append(LocalQuotaItem(
                id: "ag-\(b.key)",
                provider: b.provider,
                windowKind: b.kind,
                usedPercent: used,
                resetAt: resetAt,
                resetText: resetText?.isEmpty == true ? nil : resetText,
                plan: nil
            ))
        }
        return out
    }

    /// Parses `muse.json`.
    static func parseMuse(data: Data, now: Date = Date()) -> [LocalQuotaItem] {
        guard let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let used = resolveUsedPercent(from: obj) else { return [] }
        let resetText = (obj["reset_text"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
        let plan = (obj["plan"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
        let updated = number(obj["updated"])
        let resetAt = resolveResetDate(from: obj, updatedEpoch: updated, now: now)
        let isWeekly = (plan?.lowercased().contains("week") ?? false) || (plan?.contains("周") ?? false)
        return [
            LocalQuotaItem(
                id: "muse-main",
                provider: .muse,
                windowKind: isWeekly ? .weekly : .other,
                usedPercent: used,
                resetAt: resetAt,
                resetText: resetText?.isEmpty == true ? nil : resetText,
                plan: plan?.isEmpty == true ? nil : plan
            )
        ]
    }

    private static func resolveResetDate(from dict: [String: Any], updatedEpoch: Double?, now: Date) -> Date? {
        var epoch: Double?
        if let e = number(dict["reset_epoch"]) {
            epoch = e > 1e12 ? e / 1000 : e
        }
        if epoch == nil, let iso = (dict["reset_at"] as? String) ?? (dict["reset_time"] as? String) {
            epoch = parseISO8601(iso)
        }
        if epoch == nil, let raw = number(dict["reset_time"]) {
            epoch = raw > 1e12 ? raw / 1000 : raw
        }
        if epoch == nil, let remain = number(dict["reset_in_seconds"]), let base = updatedEpoch, base > 0 {
            epoch = base + remain
        }
        guard let epoch, epoch > now.timeIntervalSince1970 else { return nil }
        return Date(timeIntervalSince1970: epoch)
    }

    private static func parseISO8601(_ text: String) -> Double? {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let d = f.date(from: text) { return d.timeIntervalSince1970 }
        f.formatOptions = [.withInternetDateTime]
        return f.date(from: text)?.timeIntervalSince1970
    }

    private static func resolveUsedPercent(from dict: [String: Any]) -> Double? {
        if let fraction = number(dict["remaining_fraction"]) {
            return clampPercent((1.0 - fraction) * 100.0)
        }
        if let used = number(dict["used_percent"]) {
            return clampPercent(used)
        }
        if let rem = number(dict["remaining_percent"]) {
            return clampPercent(100.0 - rem)
        }
        return nil
    }

    private static func number(_ raw: Any?) -> Double? {
        if let d = raw as? Double { return d.isFinite ? d : nil }
        if let i = raw as? Int { return Double(i) }
        if let s = raw as? String, let d = Double(s), d.isFinite { return d }
        if let n = raw as? NSNumber { return n.doubleValue.isFinite ? n.doubleValue : nil }
        return nil
    }

    private static func clampPercent(_ v: Double) -> Double {
        min(100, max(0, v))
    }
}
