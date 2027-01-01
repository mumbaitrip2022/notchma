import XCTest
@testable import NotchBar

final class LocalQuotaMonitorTests: XCTestCase {
    override func tearDown() {
        L10n.overrideLanguage = nil
        super.tearDown()
    }

    func testParseMuseUsesUsedPercent() {
        let json = """
        {"remaining_percent": 64, "used_percent": 36, "reset_text": "12月27日 17:40 重置", "plan": "Weekly"}
        """.data(using: .utf8)!
        let items = LocalQuotaMonitor.parseMuse(data: json)
        XCTAssertEqual(items.count, 1)
        XCTAssertEqual(items[0].provider, .muse)
        XCTAssertEqual(items[0].windowKind, .weekly)
        XCTAssertEqual(items[0].usedPercent, 36)
        XCTAssertEqual(items[0].displayResetText(), "12/27 17:40")
    }

    func testParseMuseFallsBackToRemainingPercent() {
        let json = """
        {"remaining_percent": 71, "reset_text": "12/28 08:00"}
        """.data(using: .utf8)!
        let items = LocalQuotaMonitor.parseMuse(data: json)
        XCTAssertEqual(items.count, 1)
        XCTAssertEqual(items[0].usedPercent, 29)
    }

    func testParseStructuredAntigravityAllFourWindows() {
        let now = Date(timeIntervalSince1970: 1_798_241_000)
        let json = """
        {
          "gemini": {
            "five_hour": { "used_percent": 20, "reset_epoch": 1798257987 },
            "week": { "remaining_percent": 55, "reset_epoch": 1798434700 }
          },
          "claude": {
            "five_hour": { "used_percent": 35 },
            "week": { "used_percent": 60 }
          }
        }
        """.data(using: .utf8)!
        let items = LocalQuotaMonitor.parseAntigravity(data: json, now: now)
        XCTAssertEqual(items.count, 4)
        XCTAssertEqual(items.map(\.usedPercent), [20, 45, 35, 60])
        XCTAssertEqual(items.map(\.windowKind), [.fiveHour, .weekly, .fiveHour, .weekly])
        XCTAssertNotNil(items[0].displayResetText(now: now))
        XCTAssertNotNil(items[1].displayResetText(now: now))
    }

    func testParseFlatAntigravityRemainingFraction() {
        let now = Date(timeIntervalSince1970: 1_798_241_000)
        let json = """
        {
          "updated": 1798241000,
          "quota": {
            "gemini-5h": { "remaining_fraction": 0.72, "reset_epoch": 1798257987 },
            "gemini-weekly": { "remaining_fraction": 0.82, "reset_epoch": 1798434700 },
            "3p-5h": { "remaining_fraction": 1.0 },
            "3p-weekly": { "remaining_fraction": 0.95 }
          }
        }
        """.data(using: .utf8)!
        let items = LocalQuotaMonitor.parseAntigravity(data: json, now: now)
        XCTAssertEqual(items.count, 4)
        XCTAssertEqual(items[0].usedPercent, 28, accuracy: 0.01)
        XCTAssertEqual(items[1].usedPercent, 18, accuracy: 0.01)
        XCTAssertEqual(items[2].usedPercent, 0, accuracy: 0.01)
        XCTAssertEqual(items[3].usedPercent, 5, accuracy: 0.01)
    }

    func testParseClampingAndInvalidJSON() {
        let clamp = """
        {
          "gemini": {
            "five_hour": { "used_percent": 120 },
            "week": { "used_percent": -10 }
          }
        }
        """.data(using: .utf8)!
        let items = LocalQuotaMonitor.parseAntigravity(data: clamp)
        XCTAssertEqual(items.map(\.usedPercent), [100, 0])

        let bad = "{not json".data(using: .utf8)!
        XCTAssertTrue(LocalQuotaMonitor.parseMuse(data: bad).isEmpty)
        XCTAssertTrue(LocalQuotaMonitor.parseAntigravity(data: bad).isEmpty)
    }

    func testDirectoryLoadingAndCompactBadges() throws {
        let dir = FileManager.default.temporaryDirectory
            .appendingPathComponent("notchbar-quota-test-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: dir) }
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)

        let ag = #"{"gemini":{"five_hour":{"used_percent":28},"week":{"used_percent":18}}}"#
        let muse = #"{"used_percent":36,"plan":"Weekly","reset_text":"12/27 17:40"}"#
        try Data(ag.utf8).write(to: dir.appendingPathComponent("antigravity.json"))
        try Data(muse.utf8).write(to: dir.appendingPathComponent("muse.json"))

        let monitor = LocalQuotaMonitor(directoryURL: dir, watch: false)
        XCTAssertEqual(monitor.items.count, 3)
        let badges = monitor.compactBadges()
        XCTAssertEqual(badges.map(\.tag), ["G", "M"])
        XCTAssertEqual(badges.map { Int($0.usedPercent.rounded()) }, [28, 36])
    }


    func testHugeResetEpochAndCountdownDoNotTrap() {
        let now = Date(timeIntervalSince1970: 1_798_241_000)
        let json = #"{"gemini":{"five_hour":{"used_percent":10,"reset_epoch":1e300}}}"#
        let items = LocalQuotaMonitor.parseAntigravity(data: Data(json.utf8), now: now)
        XCTAssertEqual(items.count, 1)
        XCTAssertNil(items[0].displayResetText(now: now))
        XCTAssertNil(LocalQuotaItem.formatCountdown(to: Date(timeIntervalSince1970: 1e300), now: now))
        XCTAssertEqual(LocalQuotaItem.formatCountdown(to: now.addingTimeInterval(90), now: now), "1m")
    }

    func testResetAtFallbackAndResetInSeconds() {
        let now = Date(timeIntervalSince1970: 1_798_241_000)
        let future: Double = 1_798_257_987
        let json = """
        {"gemini":{"five_hour":{"used_percent":10,"reset_at":"not-a-date","reset_time":\(future)}}}
        """.data(using: .utf8)!
        let items = LocalQuotaMonitor.parseAntigravity(data: json, now: now)
        XCTAssertEqual(items.first?.resetAt?.timeIntervalSince1970, future)

        let flat = """
        {"updated": 1798241000, "quota": {"gemini-5h": {"used_percent": 10, "reset_in_seconds": 3600}}}
        """.data(using: .utf8)!
        let relative = LocalQuotaMonitor.parseAntigravity(data: flat, now: now)
        XCTAssertEqual(relative.first?.resetAt?.timeIntervalSince1970, 1_798_244_600)
    }

    func testBadgeWidthEstimateHandlesThreeDigits() {
        let normal = CompactQuotaBadge(id: "g", tag: "G", usedPercent: 28.0, helpText: "")
        let full = CompactQuotaBadge(id: "g", tag: "G", usedPercent: 100.0, helpText: "")
        XCTAssertEqual(CompactQuotaBadges.estimatedWidth(for: []), 0)
        XCTAssertEqual(CompactQuotaBadges.estimatedWidth(for: [normal]), 54)
        XCTAssertEqual(CompactQuotaBadges.estimatedWidth(for: [full]), 60)
    }

    func testWatcherRearmsAfterDirectoryIsRecreated() throws {
        let fm = FileManager.default
        let dir = fm.temporaryDirectory
            .appendingPathComponent("notchbar-quota-watch-\(UUID().uuidString)", isDirectory: true)
        let file = dir.appendingPathComponent("antigravity.json")
        defer { try? fm.removeItem(at: dir) }
        try fm.createDirectory(at: dir, withIntermediateDirectories: true)

        func write(_ pct: Double) throws {
            try Data(#"{"gemini":{"five_hour":{"used_percent":\#(pct)}}}"#.utf8).write(to: file)
        }
        func push(_ pct: Double, _ monitor: LocalQuotaMonitor) -> Bool {
            let exp = expectation(description: "items usedPercent == \(pct)")
            var tries = 0
            func poll() {
                if monitor.items.first?.usedPercent == pct || tries > 250 {
                    exp.fulfill()
                    return
                }
                tries += 1
                if tries == 1 || tries % 10 == 0 { try? write(pct) }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.02, execute: poll)
            }
            DispatchQueue.main.async(execute: poll)
            wait(for: [exp], timeout: 6)
            return monitor.items.first?.usedPercent == pct
        }

        try write(20)
        let monitor = LocalQuotaMonitor(directoryURL: dir)
        XCTAssertEqual(monitor.items.first?.usedPercent, 20)
        // Live update proves the directory watcher is attached.
        XCTAssertTrue(push(33, monitor))

        // Delete and recreate the watched folder: the new watcher must pick up changes.
        try fm.removeItem(at: dir)
        try fm.createDirectory(at: dir, withIntermediateDirectories: true)
        XCTAssertTrue(push(55, monitor))
        withExtendedLifetime(monitor) {}
    }

    func testLocalizationDefaultsToEnglishAndSwitchesToChinese() {
        // Default under XCTest must stay English so upstream tests remain green.
        XCTAssertFalse(L10n.isChinese)
        XCTAssertEqual(L10n.Pet.noOrders, "no orders yet today")
        XCTAssertEqual(KeepAwake.presetTitle(60), "1 Hour")

        L10n.overrideLanguage = .zhHans
        XCTAssertTrue(L10n.isChinese)
        XCTAssertEqual(L10n.Pet.noOrders, "今天还没有开工记录")
        XCTAssertEqual(KeepAwake.presetTitle(60), "1 小时")

        let now = Date(timeIntervalSince1970: 1_798_241_000)
        let item = LocalQuotaItem(
            id: "t", provider: .gemini, windowKind: .fiveHour,
            usedPercent: 25, resetAt: now.addingTimeInterval(4 * 3600 + 35 * 60),
            resetText: nil, plan: nil
        )
        XCTAssertEqual(item.displayResetText(now: now), "4时35分后")

        L10n.overrideLanguage = .english
        XCTAssertEqual(item.displayResetText(now: now), "4h 35m")
    }
}
