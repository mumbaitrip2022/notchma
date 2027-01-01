import AppKit
import SwiftUI

/// Everything configurable, in one window (gear menu → Settings…, or ⌘,).
struct SettingsView: View {
    @ObservedObject var prefs: Prefs
    @ObservedObject var rules: RuleStore
    @ObservedObject var calendar: CalendarWatcher
    @ObservedObject var ledger: DayLedger
    @ObservedObject var updater: Updater
    @ObservedObject var keepAwake: KeepAwake
    @ObservedObject var lid: LidGuard
    var setLid: (Bool) -> Void
    var openUpdate: () -> Void = {}
    var openTour: () -> Void = {}
    var openReport: () -> Void = {}
    var setAgent: (Agent, Bool) -> Void
    var applyCursorMode: () -> Void
    var uninstall: () -> Void = {}

    @State private var axTrusted = Paster.canPaste

    private var updateStatus: String {
        if let r = updater.release { return L10n.Settings.updateAvailable(r.version) }
        switch updater.phase {
        case .checking: return L10n.Common.checking
        case .upToDate: return L10n.Settings.upToDate(updater.current)
        case let .failed(m): return m
        default: return L10n.Settings.currentVersion(updater.current)
        }
    }

    private var keepAwakeStatus: String {
        if let until = keepAwake.until { return L10n.t("On, ", "已开启，") + KeepAwake.remaining(until: until) }
        if keepAwake.pausedForBattery { return L10n.KeepAwake.pausedBattery }
        if keepAwake.reason == .agents { return L10n.KeepAwake.onWhileAgents }
        return L10n.KeepAwake.offNow
    }

    var body: some View {
        Form {
            Section(L10n.Settings.general) {
                Picker(L10n.Settings.language, selection: $prefs.language) {
                    ForEach(AppLanguage.allCases) { Text($0.displayName).tag($0) }
                }
                Picker(L10n.Settings.showOn, selection: $prefs.screenMode) {
                    ForEach(Prefs.ScreenMode.allCases) { Text($0.title).tag($0) }
                }
                Toggle(L10n.Settings.showVitals, isOn: $prefs.showVitals)
                Toggle(L10n.Settings.sounds, isOn: $prefs.sounds)
                Toggle(L10n.Settings.showPet, isOn: $prefs.showPet)
                if prefs.showPet {
                    TextField(L10n.Settings.petName, text: Binding(
                        get: { ledger.petName },
                        set: { let n = String($0.trimmingCharacters(in: .whitespaces).prefix(14)); if !n.isEmpty { ledger.petName = n.lowercased() } }))
                }
                Toggle(L10n.Settings.launchAtLogin, isOn: Binding(get: { prefs.launchAtLogin }, set: { prefs.launchAtLogin = $0 }))
            }

            Section {
                HStack {
                    Text("Antigravity & Muse")
                    Spacer()
                    Button(L10n.Common.openFolder) {
                        let dir = LocalQuotaMonitor.defaultDirectoryURL()
                        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
                        NSWorkspace.shared.open(dir)
                    }
                }
            } header: {
                Text(L10n.Settings.localQuotas)
            } footer: {
                Text(L10n.Settings.localQuotasDesc)
            }

            Section {
                ForEach(Agent.allCases) { agent in
                    Toggle(isOn: Binding(get: { prefs.installed.contains(agent) }, set: { setAgent(agent, $0) })) {
                        HStack(spacing: 8) {
                            AgentGlyph(agent: agent, size: 13)
                            Text(agent.name)
                            if !NotchController.agentDetected(agent) {
                                Text(L10n.Settings.notFound).font(.caption).foregroundStyle(.secondary)
                            }
                        }
                    }
                }
                Toggle(L10n.Settings.cursorApprovals, isOn: $prefs.cursorApprovals)
                    .onChange(of: prefs.cursorApprovals) { _, _ in applyCursorMode() }
                    .disabled(!prefs.installed.contains(.cursor))
            } header: {
                Text(L10n.Settings.agents)
            } footer: {
                Text(L10n.Settings.agentsFooter)
            }

            Section {
                Toggle(L10n.Settings.keepAwakeToggle, isOn: $prefs.keepAwake)
                if lid.isLaptop {
                    HStack {
                        Toggle(L10n.KeepAwake.lidClosed, isOn: Binding(
                            get: { prefs.lidClosedAwake && lid.installed }, set: setLid))
                            .disabled(lid.phase == .installing)
                        if lid.phase == .installing { ProgressView().controlSize(.small) }
                    }
                    if case let .failed(m) = lid.phase { Text(m).foregroundStyle(.orange) }
                    if lid.installed {
                        HStack {
                            Text(keepAwake.lidHeld && lid.ready ? L10n.KeepAwake.lidReady : L10n.KeepAwake.lidSetUp)
                                .foregroundStyle(keepAwake.lidHeld && lid.ready ? .green : .secondary)
                            Spacer()
                            Button(L10n.KeepAwake.removeHelper) {
                                setLid(false)
                                lid.uninstall()
                            }
                        }
                    }
                }
                Picker(L10n.Settings.onBattery, selection: $prefs.awakeBatteryFloor) {
                    ForEach([10, 20, 30, 50], id: \.self) { Text(L10n.Settings.batteryDownTo($0)).tag($0) }
                    Text(L10n.Settings.onlyPluggedIn).tag(100)
                }
                HStack {
                    Text(keepAwakeStatus).foregroundStyle(.secondary)
                    Spacer()
                    if keepAwake.isManual {
                        Button(L10n.Common.stop) { keepAwake.stop() }
                    } else {
                        Menu(L10n.KeepAwake.keepAwakeFor) {
                            ForEach(KeepAwake.presets, id: \.self) { m in
                                Button(KeepAwake.presetTitle(m)) { keepAwake.start(minutes: m) }
                            }
                            Button(L10n.KeepAwake.untilIStop) { keepAwake.start(minutes: nil) }
                        }
                        .fixedSize()
                    }
                }
            } header: {
                Text(L10n.KeepAwake.title)
            } footer: {
                Text(L10n.Settings.keepAwakeFooter)
            }

            Section {
                Toggle(L10n.Settings.autoReadOnly, isOn: $prefs.readOnlyDefaults)
                Stepper(L10n.Settings.trustWindow(prefs.trustMinutes), value: $prefs.trustMinutes, in: 5...240, step: 5)
                if rules.rules.isEmpty {
                    Text(L10n.Settings.noRules)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(rules.rules) { rule in
                        HStack {
                            Text(rule.display).font(.system(.body, design: .monospaced))
                            Text("\(rule.projectName) · \(Agent(rawValue: rule.agent)?.shortName ?? rule.agent)")
                                .foregroundStyle(.secondary)
                            Spacer()
                            Text(L10n.Settings.usedCount(rule.uses)).foregroundStyle(.secondary).monospacedDigit()
                            Button(L10n.Common.remove) { rules.remove(rule) }
                        }
                    }
                }
            } header: {
                Text(L10n.Settings.approvals)
            } footer: {
                Text(L10n.Settings.approvalsFooter)
            }

            Section {
                Toggle(L10n.Settings.nudges, isOn: $prefs.nudges)
                Toggle(L10n.Settings.meetingAware, isOn: $prefs.calendarAware)
                    .onChange(of: prefs.calendarAware) { _, on in
                        if on && calendar.access != .granted { calendar.requestAccess { ok in if !ok { prefs.calendarAware = false } } }
                        calendar.check()
                    }
                if prefs.calendarAware && calendar.access == .denied {
                    Text(L10n.Settings.calendarDenied)
                        .foregroundStyle(.orange)
                }
            } header: {
                Text(L10n.Settings.notifications)
            } footer: {
                Text(L10n.Settings.notificationsFooter)
            }

            Section {
                Toggle(L10n.Settings.watchCI, isOn: $prefs.githubCI)
                GitHubConnectRow()
            } header: {
                Text(L10n.Settings.github)
            } footer: {
                Text(L10n.Settings.githubFooter)
            }

            Section {
                Toggle(L10n.Settings.autoUpdate, isOn: $prefs.autoUpdate)
                HStack {
                    Text(updateStatus).foregroundStyle(.secondary)
                    Spacer()
                    if updater.release != nil {
                        Button(L10n.Settings.seeWhatsNew, action: openUpdate)
                    } else {
                        Button(L10n.Settings.checkNow) { updater.check(manual: true) }
                            .disabled(updater.phase == .checking)
                    }
                }
            } header: {
                Text(L10n.Settings.updates)
            } footer: {
                Text(L10n.Settings.updatesFooter)
            }

            Section(L10n.Settings.shortcuts) {
                Toggle(L10n.Settings.shortcutJump, isOn: $prefs.jumpShortcut)
                Toggle(L10n.Settings.shortcutVoice, isOn: $prefs.voice)
                LabeledContent(L10n.Settings.whileWaiting, value: L10n.Settings.approvalShortcutsVal)
            }

            Section {
                Picker(L10n.Settings.startTasksIn, selection: $prefs.launchTerminal) {
                    ForEach(Launcher.availableTerminals, id: \.id) { Text($0.name).tag($0.id) }
                }
                Toggle(L10n.Settings.autoPaste, isOn: $prefs.autoPaste)
                HStack {
                    Text(L10n.t("Accessibility", "辅助功能"))
                    Spacer()
                    if axTrusted {
                        Label(L10n.t("Granted", "已授权"), systemImage: "checkmark.circle.fill").foregroundStyle(.green)
                    } else {
                        Button(L10n.t("Grant…", "前往授权…")) {
                            Paster.requestPermission()
                            DispatchQueue.main.asyncAfter(deadline: .now() + 2) { axTrusted = Paster.canPaste }
                        }
                    }
                }
            } header: {
                Text(L10n.Settings.terminal)
            } footer: {
                Text(L10n.t(
                    "Accessibility lets NotchBar paste drafts (it never presses Return) and raise the right Warp/Ghostty window. Without it, drafts are copied and you paste.",
                    "辅助功能允许 NotchBar 将草稿自动粘贴到终端（绝不自动按回车）并唤起对应窗口；未开启时仅复制，由你手动粘贴。"
                ))
            }
        }
        .formStyle(.grouped)
        .safeAreaInset(edge: .bottom) {
            HStack {
                Text("NotchBar \(Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "")")
                    .foregroundStyle(.secondary)
                Spacer()
                Button(L10n.Settings.showTour, action: openTour)
                Button(L10n.Settings.reportProblem, action: openReport)
                Button(L10n.Settings.uninstall, role: .destructive, action: uninstall)
            }
            .padding(.horizontal, 20).padding(.vertical, 10)
            .background(.bar)
        }
        .frame(width: 560, height: 680)
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            axTrusted = Paster.canPaste
        }
    }
}

/// Hosts SettingsView in a normal window (the app itself has no Dock icon).
final class SettingsWindowController {
    private var window: NSWindow?
    private let makeView: () -> AnyView

    init(makeView: @escaping () -> AnyView) { self.makeView = makeView }

    func show() {
        if window == nil {
            let w = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 560, height: 680),
                             styleMask: [.titled, .closable, .miniaturizable], backing: .buffered, defer: false)
            w.title = "NotchBar Settings"
            w.isReleasedWhenClosed = false
            w.contentView = NSHostingView(rootView: makeView())
            w.center()
            window = w
        }
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
    }
}

/// Who NotchBar talks to GitHub as, and a one-click way to sign in.
struct GitHubConnectRow: View {
    @ObservedObject private var auth = GitHubAuth.shared

    var body: some View {
        HStack(spacing: 10) {
            GitHubMark().fill(.primary).frame(width: 16, height: 16)
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                Text(detail).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            switch auth.status {
            case .checking:
                ProgressView().controlSize(.small)
            case .connected:
                Button("Refresh") { auth.refresh() }
            case .signedOut, .noCLI:
                Button("Connect GitHub") { auth.connect() }
                    .buttonStyle(.borderedProminent)
            }
        }
        .onAppear { auth.refresh() }
    }

    private var title: String {
        switch auth.status {
        case .checking: return "Checking your GitHub login"
        case let .connected(user): return "Connected as @\(user)"
        case .signedOut: return "Not connected"
        case .noCLI: return "Not connected"
        }
    }

    private var detail: String {
        switch auth.status {
        case .checking: return " "
        case .connected: return "Private repos work too"
        case .signedOut: return "Public repos work. Connect for private ones"
        case .noCLI: return "Public repos work. Connect installs the GitHub CLI and signs you in"
        }
    }
}
