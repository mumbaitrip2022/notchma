import Foundation

/// User-selectable display language. Defaults to following macOS locale (English fallback).
enum AppLanguage: String, CaseIterable, Identifiable {
    case system
    case english
    case zhHans = "zh-Hans"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .system: return L10n.isChinese ? "跟随系统" : "System Default"
        case .english: return "English"
        case .zhHans: return "简体中文"
        }
    }
}

/// Centralized English + Simplified Chinese strings.
/// English stays the default for non-Chinese locales and unit tests so existing behavior never breaks.
enum L10n {
    nonisolated(unsafe) static var currentLanguage: AppLanguage = .system
    /// Explicit override intended for unit tests and screenshot generation.
    nonisolated(unsafe) static var overrideLanguage: AppLanguage? = nil

    private static let isTesting = NSClassFromString("XCTestCase") != nil

    static var isChinese: Bool {
        if let forced = overrideLanguage {
            return resolve(forced)
        }
        if isTesting { return false }
        return resolve(currentLanguage)
    }

    private static func resolve(_ lang: AppLanguage) -> Bool {
        switch lang {
        case .english: return false
        case .zhHans: return true
        case .system:
            return Locale.preferredLanguages.first?.lowercased().hasPrefix("zh") == true
        }
    }

    @inline(__always)
    static func t(_ en: String, _ zh: String) -> String {
        isChinese ? zh : en
    }

    // MARK: - Common

    enum Common {
        static var back: String { t("Back", "返回") }
        static var cancel: String { t("Cancel", "取消") }
        static var settings: String { t("Settings", "设置") }
        static var settingsEllipsis: String { t("Settings…", "设置…") }
        static var remove: String { t("Remove", "移除") }
        static var edit: String { t("Edit", "编辑") }
        static var copied: String { t("Copied", "已复制") }
        static var copy: String { t("Copy", "复制") }
        static var stop: String { t("Stop", "停止") }
        static var checking: String { t("Checking…", "检测中…") }
        static var justNow: String { t("just now", "刚刚") }
        static var openFolder: String { t("Open Folder", "打开目录") }
    }

    // MARK: - Screen modes

    enum Screen {
        static var follow: String { t("Follow Active Screen", "跟随当前活跃屏幕") }
        static var main: String { t("Main Display", "主显示器") }
        static var builtin: String { t("Built-in Display", "内建显示器") }
    }

    // MARK: - Menu

    enum Menu {
        static var newTask: String { t("New Task…", "新建任务…") }
        static var todayReceipt: String { t("Today's Receipt", "今日小票") }
        static func updateTo(_ v: String) -> String { t("Update to \(v)…", "更新到 \(v)…") }
        static var checkUpdates: String { t("Check for Updates…", "检查更新…") }
        static var keepAwake: String { t("Keep Awake", "保持唤醒") }
        static var quit: String { t("Quit NotchBar", "退出 NotchBar") }
        static var notFoundOnMac: String { t("Not found on this Mac", "未在此 Mac 上检测到") }
        static func endTrustFor(_ name: String) -> String { t("End trust for \(name)", "结束对 \(name) 的临时信任") }
        static var uninstallTitle: String { t("Uninstall NotchBar?", "卸载 NotchBar？") }
        static var uninstallBody: String {
            t("This removes NotchBar's hooks from your agents, turns off launch at login, and moves the app to the Trash. Your agents keep working normally.",
              "这会移除所有 Agent 的 NotchBar 钩子、关闭开机自启，并将应用移至废纸篓。你的 Agent 仍可正常工作。")
        }
        static var uninstallConfirm: String { t("Uninstall", "卸载") }
    }

    // MARK: - Home / Expanded

    enum Home {
        static var todayReceipt: String { t("Today's receipt", "今日小票") }
        static func waitingOnYouShort(_ n: Int) -> String { t("\(n) waiting", "\(n) 项等待") }
        static func waitingOnYouLong(_ n: Int) -> String { t("\(n) waiting on you", "\(n) 项等你处理") }
        static func oldest(_ age: String) -> String { t("oldest \(age)", "最早 \(age)") }
        static var nextWaiting: String { t("Next waiting", "下一个待处理") }
        static var jumpToOldestHelp: String { t("Jump to the oldest waiting session (⌃⌥J)", "跳转到最早等待的会话 (⌃⌥J)") }
        static var connect: String { t("Connect", "连接") }
        static var newTaskHelp: String { t("Start a new task", "启动新任务") }
        static func agentsWorking(_ n: Int) -> String {
            t(n == 1 ? "1 agent working" : "\(n) agents working", "\(n) 个 Agent 运行中")
        }
        static var allCaughtUp: String { t("All caught up", "全部处理完毕") }
        static func sessionCount(_ n: Int) -> String {
            t(n == 1 ? "1 session" : "\(n) sessions", "\(n) 个会话")
        }
        static func ageMinutes(_ m: Int) -> String { t("\(m)m ago", "\(m) 分钟前") }
        static func ageHoursMinutes(_ h: Int, _ m: Int) -> String { t("\(h)h \(m)m ago", "\(h)小时\(m)分前") }
        static var trustedText: String { t("trusted", "已信任") }
        static func minutesLeft(_ m: Int) -> String { t("\(m)m left", "剩 \(m) 分钟") }
        static var endTrust: String { t("End", "结束") }
        static var waitingOnYouHelp: String { t("Waiting on you", "等待你的回应") }
        static var finishedUnreviewedHelp: String { t("Finished, not reviewed yet", "已完成，尚未查看") }
        static func planStepHelp(_ cur: Int, _ total: Int) -> String { t("Step \(cur) of \(total)", "第 \(cur)/\(total) 步") }
        static var costHelp: String { t("Estimated API cost", "估算 API 费用") }
        static var hideDetailsHelp: String { t("Hide details", "收起详情") }
        static var showDetailsHelp: String { t("Show details", "展开详情") }
        static var jumpToCursor: String { t("Click to jump to Cursor", "点击跳转到 Cursor") }
        static var jumpToTerminal: String { t("Click to jump to terminal", "点击跳转到终端") }
        static func stepsCount(_ n: Int) -> String { t("\(n) steps", "\(n) 步") }
        static var followUpQueued: String { t("follow-up queued", "追问已排队") }
        static func autoAllowedCount(_ n: Int) -> String { t("\(n) auto-allowed", "自动放行 \(n)") }
        static var openDiff: String { t("Diff", "查看改动") }
        static var openDiffHelp: String { t("Open uncommitted changes", "查看未提交的改动") }
        static var copySummary: String { t("Copy summary", "复制摘要") }
        static var copySummaryHelp: String { t("Copy a short summary of this turn", "复制本轮任务摘要") }
        static var queuedHeader: String { t("Queued next prompt", "已排队的下一条指令") }
        static var followUpPlaceholder: String { t("Queue a follow-up…", "排队一条追问…") }
        static var nextPromptPlaceholder: String { t("Send a follow-up…", "发送下一条指令…") }
        static var queuedDeliveryHint: String { t("Sends automatically when this turn finishes", "本轮结束后自动发送") }
        static func filesEdited(_ n: Int) -> String { t(n == 1 ? "1 file edited" : "\(n) files edited", "改动 \(n) 个文件") }
        static var allQuiet: String { t("All quiet", "一切安静") }
        static var connectHint: String {
            t("Connect an agent to see tasks and approvals here.", "连接一个 Agent，即可在这里查看任务进度与审批。")
        }
        static var startAgentHint: String {
            t("Start a session in Claude Code, Codex, or Cursor and it will appear here.", "在 Claude Code、Codex 或 Cursor 中启动会话后，会实时显示在这里。")
        }
    }

    // MARK: - Status / Collapsed / Waiting

    enum Status {
        static var safeToCloseLidHelp: String { t("Safe to close the lid. Your agents keep going", "可以安全合盖，Agent 会继续运行") }
        static var waitingForGitHub: String { t("waiting for GitHub", "等待 GitHub") }
        static var ciRunning: String { t("CI running", "CI 运行中") }
        static func ciProgress(_ done: Int, _ total: Int) -> String { t("CI \(done)/\(total)", "CI \(done)/\(total)") }
        static var riskyCommand: String { t("risky command", "高风险命令") }
        static func wantsTo(_ verb: String) -> String { t("wants to \(verb)", "请求\(verb)") }
        static var done: String { t("done", "完成") }
        static var finishing: String { t("Finishing…", "整理中…") }
        static var listening: String { t("Listening…", "聆听中…") }
        static var voiceHint: String { t("Speak your next prompt, release ⌃⌥V to send", "说出下一条指令，松开 ⌃⌥V 发送") }
        static var thinking: String { t("Thinking…", "思考中…") }
        static var waitingForYou: String { t("Waiting for you", "等待你回复") }
        static var ready: String { t("Ready", "就绪") }
        static var stopped: String { t("Stopped", "已停止") }
        static var handBackCursor: String { t("Handle in Cursor", "去 Cursor 处理") }
        static var handBackTerminal: String { t("Handle in terminal", "去终端处理") }
        static func waitingNeedCall(_ name: String) -> String { t("\(name) needs your call on this 👀", "\(name) 需要你拍板 👀") }
        static func waitingReadyWhenYouAre(_ name: String) -> String { t("\(name) is ready when you are", "\(name) 准备好了，随时继续") }
        static func waitingDoneCooking(_ msg: String) -> String { t("done cooking 🍳 \(msg)", "忙完了 🍳 \(msg)") }
    }

    // MARK: - Approval

    enum Approval {
        static var destructive: String { t("Destructive", "高风险") }
        static func ofTotal(_ pos: Int, _ total: Int) -> String { t("\(pos) of \(total)", "\(pos)/\(total)") }
        static func allowedBefore(_ n: Int) -> String { t("You allowed this \(n) times", "你已允许过 \(n) 次") }
        static func saveClaudeRule(_ proj: String) -> String { t("Saves a Claude rule for \(proj)", "为 \(proj) 保存 Claude 自动放行规则") }
        static func notchBarWillAnswer(_ proj: String) -> String { t("NotchBar will answer automatically for \(proj)", "NotchBar 将为 \(proj) 自动放行") }
        static var alwaysAllowPrefix: String { t("Always allow ", "始终允许 ") }
        static var alwaysAllowHelp: String { t("Always allow this command pattern here (⌃⌥A)", "在此项目中始终允许此命令 (⌃⌥A)") }
        static func trustProject(_ name: String, _ mins: Int) -> String { t("Trust \(name) for \(mins)m", "信任 \(name) \(mins) 分钟") }
        static func trustHelp(_ mins: Int) -> String { t("Auto-allow safe actions in this project for \(mins) minutes (⌃⌥T)", "在 \(mins) 分钟内自动放行此项目的安全操作 (⌃⌥T)") }
        static func allowAll(_ n: Int) -> String { t("Allow all \(n)", "全部允许 (\(n))") }
        static var allowAllHelp: String { t("Allow every waiting safe request from this session", "允许此会话中所有待审批的安全请求") }
        static func handBackHelp(_ target: String) -> String { t("Answer this in \(target) instead (esc)", "改去 \(target) 中处理 (esc)") }
        static var deny: String { t("Deny", "拒绝") }
        static var allow: String { t("Allow", "允许") }
        static var allowAnyway: String { t("Allow anyway", "仍然允许") }
        static func moreLines(_ n: Int) -> String { t("… \(n) more lines", "… 还有 \(n) 行") }
        static func title(for tool: String, displayName: String) -> String {
            switch tool {
            case "Bash": return t("Run command", "运行命令")
            case "Edit", "MultiEdit", "NotebookEdit", "apply_patch": return t("Edit file", "编辑文件")
            case "Write": return t("Write file", "写入文件")
            case "WebFetch": return t("Fetch web page", "抓取网页")
            case "WebSearch": return t("Search the web", "联网搜索")
            default: return t("Use \(displayName)", "使用 \(displayName)")
            }
        }
    }

    // MARK: - Usage & Local Quotas

    enum Usage {
        static func fullAround(_ time: String) -> String { t("full ~\(time)", "约 \(time) 满额") }
        static func limitHelp(_ agent: String, _ label: String, _ pct: Int, _ full: String?, _ reset: String?) -> String {
            if isChinese {
                var parts = ["\(agent) \(label) 额度已用 \(pct)%"]
                if let full { parts.append("按当前速度约 \(full) 用满") }
                if let reset { parts.append("\(reset) 重置") }
                return parts.joined(separator: " · ")
            } else {
                var parts = ["\(agent) \(label) limit: \(pct)% used"]
                if let full { parts.append("fills around \(full) at this pace") }
                if let reset { parts.append("resets \(reset)") }
                return parts.joined(separator: " · ")
            }
        }
        static func contextHelp(_ pct: Int, _ high: Bool) -> String {
            if isChinese {
                return high ? "上下文窗口已用 \(pct)%，即将触顶" : "上下文窗口已用 \(pct)%"
            }
            return high ? "Context window \(pct)% full" : "Context window \(pct)%"
        }
        static var quotaTitle: String { t("Quota", "额度") }
        static var windowWeek: String { t("wk", "周") }
        static var windowDefault: String { t("quota", "额度") }
        static func quotaUsed(_ pct: Int) -> String { t("\(pct)% used", "已用 \(pct)%") }
        static func resetsInDaysHours(_ d: Int, _ h: Int) -> String {
            if isChinese { return h > 0 ? "\(d)天\(h)时后" : "\(d)天后" }
            return h > 0 ? "\(d)d \(h)h" : "\(d)d"
        }
        static func resetsInHoursMinutes(_ h: Int, _ m: Int) -> String {
            if isChinese { return m > 0 ? "\(h)时\(m)分后" : "\(h)小时后" }
            return m > 0 ? "\(h)h \(m)m" : "\(h)h"
        }
        static func resetsInMinutes(_ m: Int) -> String {
            isChinese ? "\(m)分后" : "\(m)m"
        }
        static func resetsTooltip(_ clock: String, _ cd: String?) -> String {
            if isChinese {
                return cd.map { "\(clock) 重置（\($0)）" } ?? "\(clock) 重置"
            }
            return cd.map { "resets \(clock) (in \($0))" } ?? "resets \(clock)"
        }
    }

    // MARK: - Keep Awake

    enum KeepAwake {
        static var title: String { t("Keep Awake", "保持唤醒") }
        static var btnLowBatteryHelp: String { t("Keep Awake paused on low battery", "电量过低，保持唤醒已暂停") }
        static var btnLidReadyHelp: String { t("Safe to close the lid", "可以安全合盖继续运行") }
        static func btnUntilHelp(_ rem: String) -> String { t("Keeping awake (\(rem))", "保持唤醒中（\(rem)）") }
        static var btnAgentsHelp: String { t("Keeping awake while agents work", "Agent 运行期间保持唤醒") }
        static var btnIdleHelp: String { t("Keep Awake", "保持唤醒") }
        static func remainingMin(_ m: Int) -> String { t("\(m) min left", "剩 \(m) 分钟") }
        static func remainingHM(_ h: Int, _ m: Int) -> String {
            t(String(format: "%d:%02d left", h, m), String(format: "剩 %d:%02d", h, m))
        }
        static var untilStop: String { t("until you stop it", "直到手动停止") }
        static var preset30m: String { t("30 Minutes", "30 分钟") }
        static var preset1h: String { t("1 Hour", "1 小时") }
        static func presetHours(_ h: Int) -> String { t("\(h) Hours", "\(h) 小时") }
        static var untilIStop: String { t("Until I Stop It", "直到手动停止") }
        static var onWhileAgents: String { t("On while agents work", "Agent 工作时自动开启") }
        static var pausedBattery: String { t("Paused, battery is low", "电量较低，已暂停") }
        static var offNow: String { t("Off right now", "当前关闭") }
        static var keepAwakeFor: String { t("Keep Awake For…", "定时保持唤醒…") }
        static func addMinutes(_ m: Int) -> String { t("+\(m)m", "+\(m)分钟") }
        static var autoWhileWorking: String { t("Auto while agents work", "Agent 运行时自动唤醒") }
        static var lidClosed: String { t("Keep going with lid closed", "合盖后继续运行") }
        static var lidReady: String { t("Ready to close the lid", "现在可以安全合盖") }
        static var lidSetUp: String { t("Closed-lid helper is set up", "合盖助手已安装") }
        static var removeHelper: String { t("Remove Helper…", "移除助手…") }
    }

    // MARK: - Launcher

    enum Launcher {
        static var newTask: String { t("New task", "新建任务") }
        static var project: String { t("Project", "项目") }
        static var chooseFolder: String { t("Choose folder…", "选择文件夹…") }
        static var chooseProject: String { t("Choose a project", "选择一个项目") }
        static var agent: String { t("Agent", "Agent") }
        static func startAgentHelp(_ name: String) -> String { t("Start \(name)", "启动 \(name)") }
        static func notInstalledHelp(_ cmd: String) -> String { t("\(cmd) not found on PATH", "未在 PATH 中找到 \(cmd)") }
        static var options: String { t("Options", "选项") }
        static var ownWorktree: String { t("Own git worktree", "独立 git worktree") }
        static var ownWorktreeHelp: String { t("Start on a fresh branch so it won't touch your working tree", "在独立分支中工作，不影响当前工作区") }
        static var waitReset: String { t("Wait for limit reset", "等额度重置后再跑") }
        static var prompt: String { t("Prompt", "指令") }
        static var promptPlaceholder: String { t("What should it work on?", "想让它做什么？") }
        static var start: String { t("Start", "启动") }
    }

    // MARK: - Settings

    enum Settings {
        static var general: String { t("General", "通用") }
        static var language: String { t("Language", "界面语言") }
        static var showOn: String { t("Show on", "显示位置") }
        static var showVitals: String { t("Show CPU, memory and disk", "显示 CPU、内存与磁盘") }
        static var sounds: String { t("Sounds", "提示音") }
        static var showPet: String { t("Notch pet and daily receipt", "像素宠物与今日小票") }
        static var petName: String { t("Pet's name", "宠物名字") }
        static var launchAtLogin: String { t("Launch at login", "开机自动启动") }
        static var localQuotas: String { t("Local Quotas", "本地额度") }
        static var localQuotasDesc: String {
            t("Reads optional Antigravity and Muse JSON files from ~/Library/Application Support/NotchBar/quotas/. No network requests are made.",
              "读取 ~/Library/Application Support/NotchBar/quotas/ 下的可选 Antigravity / Muse 本地 JSON 文件，不发送任何网络请求。")
        }
        static var agents: String { t("Agents", "Agent 集成") }
        static var notFound: String { t("not found", "未检测到") }
        static var cursorApprovals: String { t("Approve Cursor commands in the notch", "在刘海中审批 Cursor 命令") }
        static var agentsFooter: String {
            t("NotchBar trusts its own hooks in Codex for you, so Codex shows up right away. Cursor sends every shell command through hooks, so with notch approvals on, each one waits for you.",
              "NotchBar 会自动信任 Codex 钩子，因此 Codex 会立即生效。Cursor 会通过钩子发送每条命令，开启刘海审批后每条命令都会等待你确认。")
        }
        static var keepAwakeToggle: String { t("Keep your Mac awake while agents work", "Agent 工作时防止 Mac 休眠") }
        static var onBattery: String { t("On battery", "电池供电时") }
        static func batteryDownTo(_ pct: Int) -> String { t("Keep going down to \(pct)%", "电量高于 \(pct)% 时保持") }
        static var onlyPluggedIn: String { t("Only while plugged in", "仅插电时保持") }
        static var keepAwakeFooter: String {
            t("Your Mac won't nap mid-task, and the screen can still turn off. With the lid option on, closing the lid doesn't stop your agents either. That part needs a tiny helper, set up once with your password. It only works while NotchBar keeps it going and lets your Mac sleep again within a minute if NotchBar quits. It also backs off when the battery hits your limit or the Mac runs hot.",
              "任务运行期间 Mac 不会自动休眠，但屏幕仍可正常熄灭。开启合盖运行需要一次密码授权安装轻量助手；一旦 NotchBar 退出，一分钟内自动恢复正常休眠，并在低电量或机身发热时自动退让。")
        }
        static var approvals: String { t("Approvals", "审批规则") }
        static var autoReadOnly: String { t("Auto-allow read-only commands", "自动放行只读命令") }
        static func trustWindow(_ mins: Int) -> String { t("Trust window: \(mins) minutes", "临时信任时长：\(mins) 分钟") }
        static var noRules: String {
            t("No always-allowed commands yet. You're offered one after approving the same command twice.",
              "暂无始终允许的命令。同一条命令连续批准两次后会自动提供快捷保存。")
        }
        static func usedCount(_ n: Int) -> String { t("used \(n)×", "已触发 \(n) 次") }
        static var approvalsFooter: String {
            t("Read-only: git status/diff/log, ls, cat, grep… with no pipes or redirects. Trust windows and rules never cover destructive commands.",
              "只读命令包括 git status/diff/log、ls、cat、grep 等（不含管道与重定向）。临时信任和规则永远不会放行高风险破坏性命令。")
        }
        static var notifications: String { t("Notifications", "通知与提醒") }
        static var nudges: String { t("Usage nudges (limit forecast, unused window, full context)", "用量提醒（额度预测、闲置窗口、上下文快满）") }
        static var meetingAware: String { t("Meeting awareness", "会议免打扰") }
        static var calendarDenied: String {
            t("Calendar access is off for NotchBar in System Settings › Privacy & Security › Calendars.",
              "日历权限未开启，请前往「系统设置 › 隐私与安全性 › 日历」中允许 NotchBar。")
        }
        static var notificationsFooter: String {
            t("During meetings, only approvals and urgent alerts show; the rest wait in a digest.",
              "开会期间仅显示审批和紧急警告，其余通知会在会议结束后汇总。")
        }
        static var github: String { t("GitHub", "GitHub") }
        static var watchCI: String { t("Watch GitHub Actions after an agent pushes", "Agent 推送代码后跟踪 GitHub Actions") }
        static var githubFooter: String {
            t("Shows CI for the pushed commit and taps you when it passes or fails. Public repos work as is. Private repos use your GitHub CLI login, which NotchBar borrows and never stores. Only the repo name and commit go to GitHub.",
              "显示推送提交的 CI 进度并在通过或失败时提醒你。公开仓库开箱即用；私有仓库复用本地 GitHub CLI 登录态，NotchBar 不会存储你的令牌。")
        }
        static var updates: String { t("Updates", "软件更新") }
        static var autoUpdate: String { t("Check for updates automatically", "自动检查更新") }
        static var seeWhatsNew: String { t("See what's new", "查看更新日志") }
        static var checkNow: String { t("Check now", "立即检查") }
        static func updateAvailable(_ v: String) -> String { t("NotchBar \(v) is available", "发现新版本 NotchBar \(v)") }
        static func upToDate(_ v: String) -> String { t("You're on the latest version (\(v))", "已是最新版本 (\(v))") }
        static func currentVersion(_ v: String) -> String { t("Version \(v)", "当前版本 \(v)") }
        static var updatesFooter: String {
            t("Once a day NotchBar asks GitHub for the latest release. Nothing about you or your code is sent. Updates are checked against GitHub's checksum and their code signature before they're installed.",
              "每天向 GitHub 检查一次新版本，不会上传任何个人或代码信息。安装前会校验校验和与代码签名。")
        }
        static var shortcuts: String { t("Shortcuts", "快捷键") }
        static var shortcutJump: String { t("⌃⌥J  Jump to the next thing waiting on you", "⌃⌥J  跳转到下一个待处理会话") }
        static var shortcutVoice: String { t("⌃⌥V  Dictate your next prompt", "⌃⌥V  语音口述下一条指令") }
        static var whileWaiting: String { t("While a request is waiting", "审批等待时") }
        static var approvalShortcutsVal: String { t("⌃⌥Y allow · ⌃⌥N deny · ⌃⌥A always · ⌃⌥T trust", "⌃⌥Y 允许 · ⌃⌥N 拒绝 · ⌃⌥A 始终 · ⌃⌥T 信任") }
        static var terminal: String { t("Terminal", "终端") }
        static var startTasksIn: String { t("Start new tasks in", "新建任务启动终端") }
        static var autoPaste: String { t("Paste follow-ups directly into the terminal", "自动粘贴追问到终端") }
        static var accessibilityNeeded: String {
            t("Needs Accessibility permission in System Settings › Privacy & Security › Accessibility.",
              "需要在「系统设置 › 隐私与安全性 › 辅助功能」中授权 NotchBar。")
        }
        static var openSystemSettings: String { t("Open System Settings", "打开系统设置") }
        static var helpSection: String { t("Help", "帮助") }
        static var showTour: String { t("Show Tour", "查看新手引导") }
        static var reportProblem: String { t("Report a Problem…", "反馈问题…") }
        static var uninstall: String { t("Uninstall NotchBar…", "卸载 NotchBar…") }
    }

    // MARK: - Update / Tour / Report

    enum Update {
        static func title(_ v: String) -> String { t("NotchBar \(v)", "NotchBar \(v)") }
        static var installAndRelaunch: String { t("Install & Relaunch", "安装并重启") }
        static var downloading: String { t("Downloading…", "正在下载…") }
        static var verifying: String { t("Verifying…", "正在校验…") }
        static var installing: String { t("Installing…", "正在安装…") }
        static var releaseNotes: String { t("View on GitHub", "在 GitHub 查看") }
        static var later: String { t("Later", "稍后") }
    }

    enum Report {
        static var title: String { t("Report a problem", "反馈问题") }
        static var crashPlaceholder: String { t("What were you doing right before it quit? (optional)", "崩溃前你正在做什么？（选填）") }
        static var normalPlaceholder: String { t("What happened, and what did you expect?", "发生了什么？你原本期望它怎么表现？") }
        static var addToReport: String { t("Included diagnostics", "附带诊断信息") }
        static var chipEnv: String { t("Mac & app info", "Mac 与应用信息") }
        static var chipActivity: String { t("Recent activity", "近期活动日志") }
        static var chipCrash: String { t("Crash report", "崩溃详情") }
        static var privacyNote: String {
            t("Activity logs only hold event names and timing, never your prompts, commands, code or file paths.",
              "活动日志只含事件名和耗时，绝不包含你的提示词、命令、代码或文件路径。")
        }
        static var showPreview: String { t("Preview full report", "查看将分享的完整内容") }
        static var hidePreview: String { t("Hide preview", "收起预览") }
        static var openGitHubIssue: String { t("Open GitHub Issue", "打开 GitHub Issue") }
        static var footerNote: String {
            t("Nothing is sent until you submit on GitHub. Without an account, copy and email it instead.",
              "在你于 GitHub 点击提交前不会发送任何内容；没有账号也可以直接复制发送。")
        }
    }

    enum Tour {
        static func petHelp(_ name: String) -> String { t("Pet \(name)", "摸摸 \(name)") }
        static var skip: String { t("Skip", "跳过") }
        static var next: String { t("Next", "下一步") }
        static var done: String { t("Done", "开始使用") }
    }

    // MARK: - Pet & Receipt (English matches PetTests assertions verbatim)

    enum Pet {
        static var egg: String { t("egg", "蛋") }
        static func levelTag(_ lv: Int) -> String { t("lvl \(lv)", "Lv.\(lv)") }
        static var xpEgg: String { t("0 XP · finish a task to hatch", "0 XP · 完成首个任务即可孵化") }
        static func xpToNext(_ xp: String, _ next: String, _ lv: Int) -> String {
            t("\(xp) / \(next) XP to lvl \(lv)", "\(xp) / \(next) XP 升至 Lv.\(lv)")
        }
        static func streakDays(_ d: Int) -> String { t("\(d)-day streak", "连续 \(d) 天") }
        static var streakHelp: String {
            t("One missed day a week doesn't break your streak. Hit 30 for a golden flame.",
              "每周允许漏签 1 天不断签；满 30 天解锁金色火焰。")
        }
        static var postIt: String { t("Post it", "发帖晒图") }
        static var postHelp: String { t("Copies the image and opens a post, just hit ⌘V", "复制小票图片并打开发帖页，直接 ⌘V 粘贴") }
        static var copyImageHelp: String { t("Copy today's receipt image", "将今日小票复制为图片") }
        static var saveDesktopHelp: String { t("Save today's receipt to Desktop", "将今日小票保存到桌面") }
        static var noHat: String { t("No hat", "不戴帽子") }
        static var wearIt: String { t("Wear it", "戴上它") }
        static func hatLockedHelp(_ lv: Int) -> String { t("Unlocks at level \(lv). Hover to try on", "Lv.\(lv) 解锁，悬停可试戴") }
        static var hoverPreviewHelp: String { t("Hover to preview", "悬停预览外观") }
        static var makingGif: String { t("making it…", "生成中…") }
        static func showReveal(_ emoji: String) -> String { t("Reveal \(emoji)", "生成 \(emoji) 动图") }
        static func revealHelp(_ pet: String, _ name: String) -> String {
            t("Save a GIF of \(pet) unlocking \(name) to Desktop", "生成 \(pet) 解锁 \(name) 的 GIF 并保存到桌面")
        }
        static var copyImgFailed: String { t("couldn't make the image", "图片生成失败") }
        static var copyImgDone: String { t("image copied ✨", "已复制图片 ✨") }
        static var saveImgFailed: String { t("couldn't save the image", "保存失败") }
        static var savedDesktop: String { t("saved to your Desktop", "已保存到桌面") }

        static var moodEgg: String { t("still a warm egg 🥚", "还是颗暖呼呼的蛋 🥚") }
        static var moodHappy: String { t("well fed and happy 😌", "刚吃饱，心情超好 😌") }
        static var moodContent: String { t("hanging out", "状态不错，舒舒服服") }
        static var moodHungry: String { t("getting hungry 🍪", "有点饿了，喂条指令吧 🍪") }
        static var moodSleepy: String { t("fast asleep 💤", "睡着了，嘘 💤") }

        static var nextEgg: String { t("Hatches on your first task 🐣", "完成第一个任务后孵化 🐣") }
        static var nextMax: String { t("Max level unlocked 🌟", "已经满级封神啦 🌟") }
        static func nextUnlock(_ lv: Int, _ name: String, _ emoji: String) -> String {
            t("Level \(lv): \(name) \(emoji)", "Lv.\(lv) 解锁 \(name) \(emoji)")
        }

        // Receipt strings (English verbatim for PetTests)
        static var receiptSub: String { t("daily agent receipt", "今日 Agent 小票") }
        static func servedBy(_ name: String) -> String { t("served by \(name)", "值班宠物 \(name)") }
        static var noOrders: String { t("no orders yet today", "今天还没有开工记录") }
        static func waitingPrompt(_ name: String) -> String { t("\(name) is waiting for a prompt", "\(name) 正等着你的第一条指令") }
        static var tasksShipped: String { t("tasks shipped", "完成任务") }
        static var filesTouched: String { t("files touched", "涉及文件") }
        static var lines: String { t("lines", "代码行数") }
        static var commandsRun: String { t("commands run", "执行命令") }
        static var tests: String { t("tests", "测试结果") }
        static var youApproved: String { t("you approved", "手动审批") }
        static func deniedInline(_ a: Int, _ d: Int) -> String { t("\(a) (\(d) denied)", "\(a) 通过 / \(d) 拒绝") }
        static var autoApproved: String { t("auto-approved", "自动放行") }
        static var tokens: String { t("tokens", "算力 tokens") }
        static var total: String { t("TOTAL", "合计") }
        static var apiValueNote: String { t("at API rates, included in your plan", "按 API 折算，订阅套餐内不另收费") }
        static var topProject: String { t("top project", "主力项目") }
        static var longestTask: String { t("longest task", "最长任务") }
        static var streak: String { t("streak", "连续打卡") }
        static func streakVal(_ d: Int) -> String { t("🔥 \(d) days", "🔥 \(d) 天") }
        static var centuryClub: String { t("★ ★ CENTURY CLUB ★ ★", "★ ★ 百日成就 ★ ★") }
        static var goldenStreak: String { t("★ GOLDEN STREAK ★", "★ 金色连胜 ★") }
        static var thankYou: String { t("thank you for shipping", "感谢今天认真交付") }
    }

    // MARK: - Banners

    enum Banner {
        static func receiptPrinted(_ name: String) -> String { t("\(name) printed today's receipt", "\(name) 打好了今天的小票") }
        static func receiptPrintedSub(_ n: Int) -> String { t("\(n) tasks shipped. Tap to see", "共完成 \(n) 个任务，点击查看") }
        static func newVersionTitle(_ v: String) -> String { t("NotchBar \(v) is out", "NotchBar \(v) 已发布") }
        static func tapWhatsNew(_ head: String) -> String { t("\(head). Tap to see what's new", "\(head)，点击查看更新") }
        static var latestTitle: String { t("You're up to date", "已是最新版本") }
        static func latestSub(_ v: String) -> String { t("NotchBar \(v) is the latest", "NotchBar \(v) 已是最新") }
        static var updateFailed: String { t("Update check failed", "检查更新失败") }
        static func updatedTitle(_ v: String) -> String { t("Updated to \(v)", "已更新到 \(v)") }
        static func updatedSub(_ name: String) -> String { t("\(name) says hi from the new version", "\(name) 在新版本里向你问好") }
        static var crashedTitle: String { t("NotchBar quit unexpectedly last time", "NotchBar 上次意外退出了") }
        static var crashedSub: String { t("Tap to send a report", "点击发送崩溃报告") }
        static var lowBatSleepTitle: String { t("Keep Awake paused on low battery", "电量过低，保持唤醒已暂停") }
        static var lowBatSleepSub: String { t("Plug in to keep going", "接通电源后将自动恢复") }
        static func diskLowTitle(_ free: String) -> String { t("Disk almost full (\(free) free)", "磁盘空间不足（仅剩 \(free)）") }
        static var diskCriticalSub: String { t("Free up space soon so builds don't fail", "请尽快清理空间，以免构建失败") }
        static var diskWarnSub: String { t("Getting tight on storage", "剩余可用空间偏低") }
        static var memLowTitle: String { t("Memory pressure is high", "内存压力过高") }
        static var memLowSub: String { t("Close heavy apps if things slow down", "如感觉卡顿可关闭部分占用高的应用") }
        static var dictationUnavailable: String { t("Dictation unavailable", "语音输入不可用") }
        static var copiedDictation: String { t("Copied your dictation", "已复制语音转写结果") }
        static func queuedForProject(_ proj: String) -> String { t("Queued for \(proj)", "已为 \(proj) 排队指令") }
        static var lidReadyTitle: String { t("Closed-lid mode ready", "合盖运行已就绪") }
        static var lidReadySubNow: String { t("Safe to close the lid while agents work", "Agent 运行期间可以安全合盖") }
        static var lidReadySubAuto: String { t("Activates automatically whenever an agent works", "每当 Agent 工作时自动生效") }
        static var lidTipTitle: String { t("Tip: keep going with the lid closed", "提示：支持合盖后继续运行") }
        static var lidTipSub: String { t("Tap to turn on closed-lid Keep Awake", "点击开启合盖保持唤醒") }
    }
}
