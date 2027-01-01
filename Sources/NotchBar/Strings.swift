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
    private static let lock = NSLock()
    private static var storedLanguage: AppLanguage = .system
    private static var storedOverride: AppLanguage?

    /// Thread-safe because parsing and update checks can read localized strings off the main thread.
    static var currentLanguage: AppLanguage {
        get { lock.lock(); defer { lock.unlock() }; return storedLanguage }
        set { lock.lock(); defer { lock.unlock() }; storedLanguage = newValue }
    }

    /// Explicit override intended for unit tests and screenshot generation.
    static var overrideLanguage: AppLanguage? {
        get { lock.lock(); defer { lock.unlock() }; return storedOverride }
        set { lock.lock(); defer { lock.unlock() }; storedOverride = newValue }
    }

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
            t("This disconnects Claude Code, Codex and Cursor (only NotchBar's entries are removed from their settings), then moves NotchBar to the Trash. If you set up the closed-lid helper, macOS asks for your password to remove it.",
              "这会断开 Claude Code、Codex 和 Cursor（仅移除设置中属于 NotchBar 的条目），然后将 NotchBar 移至废纸篓。如果安装过合盖助手，macOS 会要求输入密码来移除它。")
        }
        static var uninstallConfirm: String { t("Uninstall", "卸载") }
        static func onRemaining(_ remaining: String) -> String { t("On, \(remaining)", "已开启，\(remaining)") }
        static var add15: String { t("Add 15 Minutes", "延长 15 分钟") }
        static var stopKeeping: String { t("Stop Keeping Awake", "停止保持唤醒") }
        static func forPreset(_ title: String) -> String { t("For \(title)", "保持 \(title)") }
        static var whileAgents: String { t("While Agents Work", "Agent 工作时保持") }
        static var withLidClosed: String { t("With the Lid Closed", "合盖时保持") }
        static var withLidClosedEllipsis: String { t("With the Lid Closed…", "合盖时保持…") }
        static var openKeepAwake: String { t("Open Keep Awake", "打开保持唤醒") }
    }

    // MARK: - Home / Expanded

    enum Home {
        static var todayReceipt: String { t("Today's receipt", "今日小票") }
        static func waitingOnYouShort(_ n: Int) -> String { t("\(n) waiting", "\(n) 项等待") }
        static func waitingOnYouLong(_ n: Int) -> String { t("\(n) waiting on you", "\(n) 项等你处理") }
        static func oldest(_ age: String) -> String { t("oldest \(age)", "最早 \(age)") }
        static var nextWaiting: String { t("Next", "下一个待处理") }
        static var jumpToOldestHelp: String { t("Jump to the oldest thing waiting on you (⌃⌥J)", "跳转到最早等待的会话 (⌃⌥J)") }
        static var connect: String { t("Connect", "连接") }
        static var newTaskHelp: String { t("Start a new agent task", "启动新任务") }
        static func agentsWorking(_ n: Int) -> String {
            t(n == 1 ? "1 agent working" : "\(n) agents working", "\(n) 个 Agent 运行中")
        }
        static var allCaughtUp: String { t("All caught up", "全部处理完毕") }
        static func sessionCount(_ n: Int) -> String {
            t(n == 1 ? "1 session" : "\(n) sessions", "\(n) 个会话")
        }
        static func ageMinutes(_ m: Int) -> String { t("\(m)m", "\(m) 分钟") }
        static func ageHoursMinutes(_ h: Int, _ m: Int) -> String { t("\(h)h \(m)m", "\(h)小时\(m)分") }
        static func minutesLeft(_ m: Int) -> String { t("\(m)m left", "剩 \(m) 分钟") }
        static var endTrust: String { t("End", "结束") }
        static var waitingOnYouHelp: String { t("Waiting on you", "等待你的回应") }
        static var finishedUnreviewedHelp: String { t("Finished, not reviewed yet", "已完成，尚未查看") }
        static func planStepHelp(_ cur: Int, _ total: Int) -> String { t("Step \(cur) of \(total) in its plan", "计划第 \(cur)/\(total) 步") }
        static var costHelp: String { t("API-equivalent cost of the last task (not billed on Pro/Max)", "上一任务的 API 折算费用（Pro/Max 套餐不另计费）") }
        static var bannerCostHelp: String { t("Cost is the API-equivalent value; it isn't billed on a Pro/Max plan.", "费用为 API 折算价值，Pro/Max 套餐不另计费。") }
        static var hideDetailsHelp: String { t("Hide details", "收起详情") }
        static var answerReviewHelp: String { t("Answer, review and next prompt", "回复、查看并发送下一条指令") }
        static func jumpTo(_ target: String) -> String { t("Jump to \(target)", "跳转到 \(target)") }
        static var itsTerminal: String { t("its terminal", "终端") }
        static func stepsCount(_ n: Int) -> String { t("\(n) step\(n == 1 ? "" : "s")", "\(n) 步") }
        static var followUpQueued: String { t("follow-up queued", "追问已排队") }
        static func autoAllowedCount(_ n: Int) -> String { t("\(n) auto-allowed", "自动放行 \(n)") }
        static var openDiff: String { t("Open diff", "查看改动") }
        static var openDiffHelp: String { t("Open the project's uncommitted changes in your editor", "在编辑器中打开项目未提交的改动") }
        static var copySummary: String { t("Copy summary", "复制摘要") }
        static var copySummaryHelp: String { t("Commit-style summary: what it did, files, tests", "提交摘要风格：做了什么、涉及文件与测试") }
        static var queuedHeader: String { t("Queued, sends when it finishes", "已排队，完成后自动发送") }
        static var followUpPlaceholder: String { t("Follow-up for when it finishes…", "排队一条追问…") }
        static var nextPromptPlaceholder: String { t("Next prompt…", "发送下一条指令…") }
        static var queuedDeliveryHint: String { t("Sends itself the moment it finishes. No copy paste needed", "本轮结束后自动发送，无需复制粘贴") }
        static func filesEdited(_ n: Int) -> String { t("\(n) file\(n == 1 ? "" : "s") edited", "改动 \(n) 个文件") }
        static var allQuiet: String { t("All quiet", "一切安静") }
        static var connectHint: String {
            t("Connect Claude Code, Codex or Cursor from the gear menu.", "在齿轮菜单中连接 Claude Code、Codex 或 Cursor。")
        }
        static var startAgentHint: String {
            t("Start an agent with + and it shows up here.", "点击 + 启动一个 Agent，它就会出现在这里。")
        }
    }

    // MARK: - Status / Collapsed / Waiting

    enum Status {
        static var safeToCloseLidHelp: String { t("Safe to close the lid. Your agents keep going", "可以安全合盖，Agent 会继续运行") }
        static var waitingForGitHub: String { t("waiting for GitHub", "等待 GitHub") }
        static var ciRunning: String { t("CI running", "CI 运行中") }
        static func ciProgress(_ done: Int, _ total: Int) -> String { t("CI \(done)/\(total)", "CI \(done)/\(total)") }
        static var ciIsRunning: String { t("CI is running", "CI 正在运行") }
        static var riskyCommand: String { t("risky command", "高风险命令") }
        static func wantsTo(_ verb: String) -> String { t("wants to \(verb)", "请求\(verb)") }
        static var done: String { t("done", "完成") }
        static var finishing: String { t("Finishing…", "整理中…") }
        static var listening: String { t("Listening…", "聆听中…") }
        static var voiceHint: String { t("Say your next instruction · ⌃⌥V to finish", "说出下一条指令 · ⌃⌥V 结束") }
        static var waitingForYou: String { t("Waiting for you", "等待你回复") }
        static var handBackCursor: String { t("In Cursor", "去 Cursor") }
        static var handBackTerminal: String { t("Terminal", "去终端") }
        static func waitingNeedCall(_ name: String) -> String { t("\(name) needs your call on this 👀", "\(name) 需要你拍板 👀") }
        static func waitingDoneCooking(_ msg: String) -> String { t("done cooking 🍳 \(msg)", "忙完了 🍳 \(msg)") }

        static var statusIdle: String { t("Idle", "空闲") }
        static func statusNeedsApproval(_ tool: String) -> String { t("Needs approval · \(tool)", "等待审批 · \(tool)") }
        static var statusDone: String { t("Done", "已完成") }

        static func alertStuck(_ m: Int) -> String { t("May be stuck · quiet for \(m)m", "可能卡住 · 已安静 \(m) 分钟") }
        static func alertLooping(_ what: String, _ n: Int) -> String { t("Looping · \(what) ×\(n)", "循环中 · \(what) ×\(n)") }
        static func alertFailing(_ what: String, _ n: Int) -> String { t("Failing · \(what) ×\(n)", "失败中 · \(what) ×\(n)") }
        static func alertStuckDetail(_ m: Int) -> String { t("No activity for \(m) minutes", "已 \(m) 分钟无活动") }
        static func alertLoopingDetail(_ what: String, _ n: Int) -> String { t("Ran \(what) \(n) times in 10 minutes", "10 分钟内运行了 \(n) 次 \(what)") }
        static func alertFailingDetail(_ what: String, _ n: Int) -> String { t("\(what) failed \(n) times in a row", "\(what) 连续失败 \(n) 次") }
    }

    // MARK: - Approval

    enum Approval {
        static var destructive: String { t("Destructive", "高风险") }
        static func ofTotal(_ pos: Int, _ total: Int) -> String { t("\(pos) of \(total)", "\(pos)/\(total)") }
        static func allowedBefore(_ n: Int) -> String { t("Allowed \(n)× before", "你已允许过 \(n) 次") }
        static func saveClaudeRule(_ proj: String) -> String { t("Saves a Claude permission rule for \(proj)", "为 \(proj) 保存 Claude 自动放行规则") }
        static func notchBarWillAnswer(_ proj: String) -> String { t("NotchBar will answer it for you in \(proj)", "NotchBar 将为 \(proj) 自动放行") }
        static var alwaysAllowPrefix: String { t("Always allow ", "始终允许 ") }
        static var alwaysAllowHelp: String { t("Allow now and stop asking for this in this project", "现在允许，并在此项目中不再询问") }
        static func trustProject(_ name: String, _ mins: Int) -> String { t("Trust \(name) for \(mins)m", "信任 \(name) \(mins) 分钟") }
        static func trustHelp(_ mins: Int) -> String {
            t("Allow this, and auto-allow safe commands and in-project edits here for \(mins) minutes. Destructive commands still ask.",
              "允许本次操作，并在 \(mins) 分钟内自动放行此项目的安全命令与项目内编辑；高风险命令仍会询问。")
        }
        static func allowAll(_ n: Int) -> String { t("Allow all \(n)", "全部允许 (\(n))") }
        static var allowAllHelp: String { t("Allow every pending safe request from this agent", "允许此 Agent 所有待审批的安全请求") }
        static func handBackHelp(_ cursor: Bool) -> String {
            cursor ? t("Answer this one in Cursor instead", "改去 Cursor 中处理 (esc)")
                   : t("Answer this one in the terminal instead", "改去终端中处理 (esc)")
        }
        static var deny: String { t("Deny", "拒绝") }
        static var allow: String { t("Allow", "允许") }
        static var allowAnyway: String { t("Allow anyway", "仍然允许") }
        static func moreLines(_ n: Int) -> String { t("\(n) more lines", "… 还有 \(n) 行") }
        static func title(for tool: String, displayName: String) -> String {
            switch tool {
            case "Bash": return t("Run this command?", "运行命令")
            case "Edit", "MultiEdit", "NotebookEdit", "apply_patch": return t("Apply this edit?", "编辑文件")
            case "Write": return t("Create this file?", "写入文件")
            case "WebFetch": return t("Fetch this page?", "抓取网页")
            case "WebSearch": return t("Search the web?", "联网搜索")
            default: return t("Allow \(displayName)?", "使用 \(displayName)")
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
                return "\(agent) \(label) limit: \(pct)% used"
                    + (full.map { ", full by \($0) at this pace" } ?? "")
                    + (reset.map { ", resets \($0)" } ?? "")
            }
        }
        static func contextHelp(_ pct: Int) -> String {
            if isChinese {
                return "上下文窗口已用 \(pct)%" + (pct >= 80 ? "，即将压缩" : "")
            }
            return "Context \(pct)% used" + (pct >= 80 ? ", will compact soon" : "")
        }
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
        static func windowName(_ label: String) -> String {
            label == "5h" ? t("5-hour", "5 小时") : label.lowercased()
        }
    }

    // MARK: - Keep Awake

    enum KeepAwake {
        static var title: String { t("Keep Awake", "保持唤醒") }
        static var btnLowBatteryHelp: String { t("Battery's low, so your Mac can sleep. Plug in to keep your agents going", "电量较低，Mac 可以休眠；插电后继续为 Agent 保持唤醒") }
        static var btnLidReadyHelp: String { t("Keeping your Mac awake. Safe to close the lid", "保持唤醒中，可以安全合盖") }
        static func btnUntilHelp(_ rem: String) -> String { t("Keeping your Mac awake, \(rem)", "保持唤醒中，\(rem)") }
        static var btnAgentsHelp: String { t("Keeping your Mac awake while agents work", "Agent 运行期间保持唤醒") }
        static var btnIdleHelp: String { t("Keep awake: stay up while agents work, even with the lid closed", "保持唤醒：Agent 工作时不休眠，合盖也可以继续") }
        static func remainingMin(_ m: Int) -> String { t("\(m) min left", "剩 \(m) 分钟") }
        static func remainingHM(_ h: Int, _ m: Int) -> String {
            t(String(format: "%d:%02d left", h, m), String(format: "剩 %d:%02d", h, m))
        }
        static var untilStop: String { t("until you stop it", "直到手动停止") }
        static var preset1h: String { t("1 Hour", "1 小时") }
        static func presetHours(_ h: Int) -> String { t("\(h) Hours", "\(h) 小时") }
        static func addMinutes(_ m: Int) -> String { t("+\(m) min", "+\(m) 分钟") }
        static var untilIStop: String { t("Until I Stop It", "直到手动停止") }
        static var onWhileAgents: String { t("On while agents work", "Agent 工作时自动开启") }
        static var pausedBattery: String { t("Paused, battery is low", "电量较低，已暂停") }
        static var offNow: String { t("Off right now", "当前关闭") }
        static var keepAwakeFor: String { t("Keep Awake For…", "定时保持唤醒…") }
        static var lidClosed: String { t("Keep going with the lid closed", "合盖后继续运行") }
        static var lidReady: String { t("Ready to close the lid", "现在可以安全合盖") }
        static var lidSetUp: String { t("Closed-lid helper is set up", "合盖助手已安装") }
        static var removeHelper: String { t("Remove Helper…", "移除助手…") }
        static var lidSettingUp: String { t("Setting up, check for the password box", "正在设置，请留意密码输入框") }
        static var lidSwitchHint: String { t("One switch. Your Mac asks for your password once.", "只需一个开关，Mac 会询问一次密码。") }
        static var lidHot: String { t("Paused, your Mac is running hot", "机身较热，已暂停") }
        static var lidGettingReady: String { t("Getting ready, hold the lid a sec", "正在准备，请先别合盖") }
        static var lidKicksIn: String { t("Kicks in whenever your Mac is kept awake", "只要 Mac 保持唤醒就会生效") }
        static var autoCardTitle: String { t("Stay awake while agents work", "Agent 工作时保持唤醒") }
        static func batterySummary(pluggedIn: Bool?, percent: Int?, floor: Int) -> String {
            let rule = floor >= 100
                ? t("only stays up while plugged in", "仅插电时保持")
                : t("keeps going down to \(floor)%", "电量高于 \(floor)% 时保持")
            guard let pluggedIn else { return t("Plugged in, so no battery limit", "已插电，无电池限制") }
            let state = pluggedIn ? t("Plugged in", "已插电") : t("Battery at \(percent ?? 0)%", "当前电量 \(percent ?? 0)%")
            return state + t(", ", "，") + rule
        }
    }

    // MARK: - Launcher

    enum Launcher {
        static var newTask: String { t("New task", "新建任务") }
        static var project: String { t("Project", "项目") }
        static var chooseFolder: String { t("Choose folder…", "选择文件夹…") }
        static var chooseProject: String { t("Choose a project", "选择一个项目") }
        static var agent: String { t("Agent", "Agent") }
        static func startAgentHelp(_ name: String) -> String { t("Start \(name)", "启动 \(name)") }
        static func notInstalledHelp(_ cmd: String) -> String { t("\(cmd) isn't installed", "未安装 \(cmd)") }
        static var options: String { t("Options", "选项") }
        static var ownWorktree: String { t("Own worktree", "独立 git worktree") }
        static var ownWorktreeHelp: String { t("Run in a separate git worktree on a new branch, so parallel agents don't collide", "在独立分支的 git worktree 中运行，避免并行 Agent 互相干扰") }
        static func atReset(_ clock: String) -> String { t("Start at reset (\(clock))", "重置时启动 (\(clock))") }
        static func atResetHelp(_ name: String) -> String { t("Start automatically when \(name)'s usage window resets", "在 \(name) 额度重置时自动启动") }
        static var promptPlaceholder: String { t("What should it do?", "想让它做什么？") }
        static var start: String { t("Start", "启动") }
        static var schedule: String { t("Schedule", "定时启动") }
        static func scheduledCount(_ n: Int) -> String { t("\(n) scheduled", "已排定 \(n) 个") }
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
        static var githubChecking: String { t("Checking your GitHub login", "正在检查 GitHub 登录") }
        static func githubConnected(_ user: String) -> String { t("Connected as @\(user)", "已连接 @\(user)") }
        static var githubNotConnected: String { t("Not connected", "未连接") }
        static var githubDetailConnected: String { t("Private repos work too", "私有仓库也可用") }
        static var githubDetailSignedOut: String { t("Public repos work. Connect for private ones", "公开仓库可用；连接后可查看私有仓库") }
        static var githubDetailNoCLI: String { t("Public repos work. Connect installs the GitHub CLI and signs you in", "公开仓库可用；连接会安装 GitHub CLI 并登录") }
        static var githubRefresh: String { t("Refresh", "刷新") }
        static var githubConnect: String { t("Connect GitHub", "连接 GitHub") }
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
        static var autoPaste: String { t("Paste drafts into the terminal", "自动粘贴追问到终端") }
        static var accessibility: String { t("Accessibility", "辅助功能") }
        static var granted: String { t("Granted", "已授权") }
        static var grant: String { t("Grant…", "前往授权…") }
        static var terminalFooter: String {
            t("Accessibility lets NotchBar paste drafts (it never presses Return) and raise the right Warp/Ghostty window. Without it, drafts are copied and you paste.",
              "辅助功能允许 NotchBar 将草稿自动粘贴到终端（绝不自动按回车）并唤起对应窗口；未开启时仅复制，由你手动粘贴。")
        }
        static var showTour: String { t("Show Tour", "查看新手引导") }
        static var reportProblem: String { t("Report a Problem…", "反馈问题…") }
        static var uninstall: String { t("Uninstall NotchBar…", "卸载 NotchBar…") }
    }

    // MARK: - Update

    enum Update {
        static var whatsNewTitle: String { t("What's new", "更新内容") }
        static var updatesTitle: String { t("Updates", "软件更新") }
        static var newVersionTitle: String { t("New version", "新版本") }
        static var newestSubtitle: String { t("you're on the newest NotchBar ✨", "你已在用最新版 NotchBar ✨") }
        static var checkingGitHub: String { t("checking GitHub…", "正在检查 GitHub…") }
        static var latestSubtitle: String { t("you're on the latest ✨", "已是最新版本 ✨") }
        static var checksDaily: String { t("NotchBar checks for updates once a day", "NotchBar 每天检查一次更新") }
        static var whatsNewHeading: String { t("WHAT'S NEW", "更新内容") }
        static var installAndRelaunch: String { t("Update and restart", "更新并重启") }
        static var later: String { t("Later", "稍后") }
        static var releaseNotes: String { t("Release notes", "更新日志") }
        static func downloading(_ pct: Int) -> String { t("downloading \(pct)%", "正在下载 \(pct)%") }
        static var verifying: String { t("checking it's the real deal 🔍", "正在校验安装包 🔍") }
        static var installing: String { t("swapping in the new version", "正在替换新版本") }
        static var relaunching: String { t("see you in a sec 👋", "马上回来 👋") }
        static var tryAgain: String { t("Try again", "重试") }
        static var openReleasePage: String { t("Open release page", "打开发布页") }
        static var checking: String { t("checking…", "检查中…") }
        static var checkForUpdates: String { t("Check for updates", "检查更新") }
        static func readyHelp(_ v: String) -> String { t("NotchBar \(v) is ready. Click to see what's new", "NotchBar \(v) 已就绪，点击查看更新内容") }
    }

    // MARK: - Report

    enum Report {
        static var title: String { t("Report a problem", "反馈问题") }
        static var fallbackCrash: String { t("NotchBar crashed", "NotchBar 崩溃了") }
        static var fallbackProblem: String { t("Problem report", "问题反馈") }
        static var crashPlaceholder: String { t("What were you doing when it crashed? (optional)", "崩溃前你正在做什么？（选填）") }
        static var normalPlaceholder: String { t("What happened, and what did you expect?", "发生了什么？你原本期望它怎么表现？") }
        static var addToReport: String { t("ADD TO THE REPORT", "附带诊断信息") }
        static var chipEnv: String { t("Mac and app info", "Mac 与应用信息") }
        static var chipActivity: String { t("Recent activity", "近期活动") }
        static var chipCrash: String { t("Crash details", "崩溃详情") }
        static var privacyNote: String {
            t("Activity is event names and timings only. Never your prompts, commands, code or file paths.",
              "活动日志只含事件名和耗时，绝不包含你的提示词、命令、代码或文件路径。")
        }
        static var showPreview: String { t("See exactly what's shared", "查看将分享的完整内容") }
        static var hidePreview: String { t("Hide what's shared", "收起预览") }
        static var openGitHubIssue: String { t("Open GitHub issue", "打开 GitHub Issue") }
        static var footerNote: String {
            t("Nothing is sent until you press Submit on GitHub. No GitHub account? Copy it and send it any way you like.",
              "在你于 GitHub 点击提交前不会发送任何内容；没有账号也可以复制后自行发送。")
        }
        static func crashedAgo(_ ago: String) -> String { t("NotchBar crashed \(ago) 😵", "NotchBar 崩溃于 \(ago) 😵") }
        static var crashSavedFallback: String { t("macOS saved a crash report. It's included below.", "macOS 已保存崩溃报告，附在下方。") }
        static var openedFeedback: String { t("opened GitHub. full report is on your clipboard too", "已打开 GitHub，完整报告也已复制到剪贴板") }
        static var copiedFeedback: String { t("copied ✨", "已复制 ✨") }
        static func minutesAgo(_ m: Int) -> String { t("\(m) min ago", "\(m) 分钟前") }
        static func hoursAgo(_ h: Int) -> String { t("\(h)h ago", "\(h) 小时前") }
        static func onDate(_ d: String) -> String { t("on \(d)", "\(d)") }
    }

    // MARK: - Tour

    enum Tour {
        static var welcome: String { t("Welcome to NotchBar", "欢迎使用 NotchBar") }
        static func progress(_ step: Int, _ total: Int) -> String { t("Quick tour · \(step) of \(total)", "快速导览 · 第 \(step)/\(total) 步") }
        static var skip: String { t("Skip", "跳过") }
        static func petHelp(_ name: String) -> String { t("Click to pet \(name)", "点击摸摸 \(name)") }
        static func hi(_ name: String) -> String { t("hi, I'm \(name) 👋", "嗨，我是 \(name) 👋") }
        static var intro: String {
            t("I live in your notch and keep an eye on Claude Code, Codex and Cursor, so you can stop babysitting terminals.",
              "我住在你的刘海里，帮你盯着 Claude Code、Codex 和 Cursor，不用再守着终端。")
        }
        static var stillEgg: String { t("I'm still an egg. finish one task and I hatch 🐣", "我还是颗蛋，完成一个任务我就会孵化 🐣") }
        static func levelCounting(_ lv: Int) -> String { t("level \(lv) and counting ✨", "已经 \(lv) 级，还在继续成长 ✨") }
        static var plugAgents: String { t("plug in your agents", "接入你的 Agent") }
        static var connectAll: String { t("Connect all", "全部连接") }
        static var settingsUntouched: String { t("your other settings stay untouched, and a backup is kept next to each file", "你原有的其他设置保持不变，每个文件旁都会留一份备份") }
        static var approveAnywhere: String { t("approve from anywhere", "随处审批") }
        static var approvePara: String { t("when an agent wants to run something, I pop open with the exact command. give this one a try:", "Agent 要执行操作时，我会带着完整命令弹出，来试试这个：") }
        static var glance: String { t("glance, don't switch", "看一眼，不用切换") }
        static var glanceNote: String { t("hover to see every session · click to pin · click a session to jump to its terminal", "悬停查看所有会话 · 点击固定 · 点击会话跳转到对应终端") }
        static var dayPrinted: String { t("your day, printed 🧾", "一天成果，打印成票 🧾") }
        static var dayPrintedPara: String { t("click me in the header any time and I print today's receipt: tasks, tests, lines, tokens. post it, flex a little.", "随时点击顶部的我，即可打印今日小票：任务、测试、代码行数与 tokens。晒出去小秀一下。") }
        static var shortcutJump: String { t("⌃⌥J jumps to whatever is waiting on you", "⌃⌥J 跳转到当前等你处理的事项") }
        static var allSet: String { t("you're all set ✨", "一切就绪 ✨") }
        static var openAtLogin: String { t("Open NotchBar at login", "登录时自动打开 NotchBar") }
        static var softSounds: String { t("Soft sounds for approvals and done", "审批与完成时播放轻柔提示音") }
        static var gearMenuNote: String { t("the tour and Report a Problem live in the gear menu", "导览和问题反馈都在齿轮菜单里") }
        static var connected: String { t("connected", "已连接") }
        static var notInstalled: String { t("not installed", "未安装") }
        static var sample: String { t("sample", "示例") }
        static var allowedSample: String { t("allowed. that's literally it", "已允许，就是这么简单") }
        static var deniedSample: String { t("denied. the agent gets told no and moves on", "已拒绝，Agent 会收到通知并继续") }
        static var letsGo: String { t("Let's go", "开始吧") }
        static var next: String { t("Next", "下一步") }
        static var startCoding: String { t("Start coding", "开始写代码") }
        static var runningTests: String { t("running the tests", "正在运行测试") }
    }

    // MARK: - Pet & Receipt (English matches PetTests assertions verbatim)

    enum Pet {
        static var egg: String { t("egg", "蛋") }
        static func levelTag(_ lv: Int) -> String { t("lvl \(lv)", "Lv.\(lv)") }
        static func petHelp(_ name: String) -> String { t("Pet \(name)", "宠物 \(name)") }
        static var xpEgg: String { t("0 xp. hatches after your first task", "0 XP · 完成首个任务即可孵化") }
        static func xpToNext(_ xp: String, _ next: String, _ lv: Int) -> String {
            t("\(xp) / \(next) xp to lvl \(lv)", "\(xp) / \(next) XP 升至 Lv.\(lv)")
        }
        static func streakDays(_ d: Int) -> String { t("\(d) day streak", "连续 \(d) 天") }
        static var streakHelp: String {
            t("Miss one day a week and the streak keeps going. Gold flame at 30 days.",
              "每周允许漏签 1 天不断签；满 30 天解锁金色火焰。")
        }
        static var postIt: String { t("Post it", "发帖晒图") }
        static var postHelp: String { t("Copies the receipt image and opens a post on X. Paste it in with ⌘V", "复制小票图片并打开 X 发帖页，按 ⌘V 粘贴") }
        static var copyImageHelp: String { t("Copy the receipt as an image", "将小票复制为图片") }
        static var saveDesktopHelp: String { t("Save the receipt to your Desktop", "将小票保存到桌面") }
        static var noHat: String { t("No hat", "不戴帽子") }
        static var wearIt: String { t("Wear it", "戴上它") }
        static func hatLockedHelp(_ lv: Int) -> String { t("Unlocks at lvl \(lv). Hover to try it on", "Lv.\(lv) 解锁，悬停可试戴") }
        static var hoverPreviewHelp: String { t("Hover to preview it", "悬停预览外观") }
        static var makingGif: String { t("making it…", "生成中…") }
        static func showReveal(_ emoji: String) -> String { t("Show off the \(emoji) reveal", "展示 \(emoji) 解锁动效") }
        static func revealHelp(_ pet: String, _ name: String) -> String {
            t("Makes a GIF of \(pet) twirling into \(name). Saved to your Desktop and copied, ready to post",
              "生成 \(pet) 转圈解锁 \(name) 的 GIF，保存到桌面并复制，可直接发帖")
        }
        static var copyImgFailed: String { t("couldn't make the image", "图片生成失败") }
        static var copyImgDone: String { t("copied. paste it anywhere ✨", "已复制，可粘贴到任意位置 ✨") }
        static var saveImgFailed: String { t("couldn't save it", "保存失败") }
        static var savedDesktop: String { t("saved to your Desktop", "已保存到桌面") }
        static var postImgFailed: String { t("couldn't make the image", "图片生成失败") }
        static var postImgDone: String { t("image copied. press ⌘V in the post 📸", "图片已复制，在发帖页按 ⌘V 粘贴 📸") }
        static var gifFailed: String { t("couldn't make the gif", "GIF 生成失败") }
        static var gifDone: String { t("saved to Desktop and copied ✨", "已保存到桌面并复制 ✨") }
        static func freshReceiptHelp(_ name: String) -> String { t("\(name) has a fresh receipt for you", "\(name) 有新鲜出炉的小票给你") }
        static func receiptHelp(_ name: String) -> String { t("Today's receipt from \(name)", "\(name) 的今日小票") }
        static var postShareReceipt: String { t("my AI agents' receipt for today 🧾", "我今天的 AI Agent 小票 🧾") }

        static var moodEgg: String { t("still an egg 🥚 warm and cozy", "还是颗暖呼呼的蛋 🥚") }
        static var moodHappy: String { t("just ate. vibing 😌", "刚吃饱，心情超好 😌") }
        static var moodContent: String { t("chilling, well fed", "状态不错，舒舒服服") }
        static var moodHungry: String { t("kinda hungry. feed it a prompt 🍪", "有点饿了，喂条指令吧 🍪") }
        static var moodSleepy: String { t("sleeping. shh 💤", "睡着了，嘘 💤") }

        static var nextEgg: String { t("hatches when a task finishes 🐣", "完成第一个任务后孵化 🐣") }
        static var nextMax: String { t("fully ascended. just vibes now 🌟", "已经满级封神啦 🌟") }
        static func nextUnlock(_ lv: Int, _ name: String, _ emoji: String) -> String {
            t("lvl \(lv) unlocks \(name) \(emoji)", "Lv.\(lv) 解锁 \(name) \(emoji)")
        }

        // Receipt strings (English verbatim for PetTests)
        static func servedBy(_ name: String) -> String { t("served by \(name)", "值班宠物 \(name)") }
        static var noOrders: String { t("no orders yet today", "今天还没有开工记录") }
        static func waitingPrompt(_ name: String) -> String { t("\(name) is waiting for a prompt", "\(name) 正等着你的第一条指令") }
        static var tasksShipped: String { t("tasks shipped", "完成任务") }
        static var filesTouched: String { t("files touched", "涉及文件") }
        static var lines: String { t("lines", "代码行数") }
        static var commandsRun: String { t("commands run", "执行命令") }
        static var tests: String { t("tests", "测试结果") }
        static var youApproved: String { t("you approved", "手动审批") }
        static func deniedInline(_ a: Int, _ d: Int) -> String { t("\(a)  denied \(d)", "\(a) 通过 / \(d) 拒绝") }
        static var autoApproved: String { t("auto approved", "自动放行") }
        static var tokens: String { t("tokens", "算力 tokens") }
        static var total: String { t("TOTAL", "合计") }
        static var apiValueNote: String { t("api value. your plan covers it", "按 API 折算，订阅套餐内不另收费") }
        static var topProject: String { t("top project", "主力项目") }
        static var longestTask: String { t("longest task", "最长任务") }
        static var streak: String { t("streak", "连续打卡") }
        static func streakVal(_ d: Int) -> String { t("🔥 \(d) days", "🔥 \(d) 天") }
        static var centuryClub: String { t("★ ★ century club ★ ★", "★ ★ 百日成就 ★ ★") }
        static var goldenStreak: String { t("★ golden streak ★", "★ 金色连胜 ★") }
        static var thankYou: String { t("thank you for shipping", "感谢今天认真交付") }
    }

    // MARK: - Banners

    enum Banner {
        static func newVersionTitle(_ v: String) -> String { t("NotchBar \(v) is here ✨", "NotchBar \(v) 来了 ✨") }
        static func newVersionSub(_ head: String) -> String { t("\(head). tap to see what's new", "\(head)，点击查看更新内容") }
        static var upToDateTitle: String { t("You're on the latest NotchBar ✨", "你已在用最新版 NotchBar ✨") }
        static func upToDateSub(_ v: String) -> String { t("version \(v). nothing new yet", "版本 \(v)，暂时没有新内容") }
        static var updateFailedTitle: String { t("Update didn't work", "更新失败") }
        static func updatedTitle(_ v: String) -> String { t("Updated to NotchBar \(v) 🎉", "已更新到 NotchBar \(v) 🎉") }
        static func updatedSub(_ name: String) -> String { t("\(name) unwrapped it. tap to see what's new", "\(name) 帮你拆开了，点击查看更新内容") }
        static var crashedTitle: String { t("NotchBar crashed last time 😵", "NotchBar 上次崩溃了 😵") }
        static var crashedSub: String { t("sorry about that. tap to send a report, it takes 10 seconds", "抱歉！点击发送反馈，只需 10 秒") }
        static func ciPushed(_ project: String, _ branch: String) -> String { t("\(project) pushed to \(branch)", "\(project) 已推送到 \(branch)") }
        static func ciOnItJobs(_ jobs: Int) -> String { t("CI is on it. \(jobs) jobs lined up", "CI 已启动，共 \(jobs) 个任务排队") }
        static var ciOnIt: String { t("CI is on it", "CI 已启动") }
        static func ciFailedTitle(_ project: String) -> String { t("\(project) CI failed", "\(project) CI 失败") }
        static func ciBrokeStep(_ what: String, _ step: String) -> String { t("\(what) broke at \"\(step)\"", "\(what) 在 \"\(step)\" 处失败") }
        static func ciBroke(_ what: String) -> String { t("\(what) broke. tap to see why", "\(what) 失败，点击查看原因") }
        static func ciPassedTitle(_ project: String) -> String { t("\(project) CI passed", "\(project) CI 通过") }
        static func ciPassedSub(_ took: String) -> String { t("all green in \(took). ship it", "\(took) 内全绿，可以发布") }
        static var connectGitHubTitle: String { t("Connect GitHub to see this repo's CI", "连接 GitHub 以查看此仓库的 CI") }
        static var connectGitHubSub: String { t("it's private. tap to sign in with the GitHub CLI", "这是私有仓库，点击使用 GitHub CLI 登录") }
        static func receiptTitle(_ name: String) -> String { t("\(name) printed your receipt 🧾", "\(name) 打印了你的小票 🧾") }
        static func receiptSub(_ tasks: Int) -> String { t("\(tasks) tasks shipped today. tap to see the damage", "今天完成 \(tasks) 个任务，点击查看战果") }
        static func hatchedTitle(_ name: String) -> String { t("\(name) just hatched 🐣", "\(name) 刚刚孵化 🐣") }
        static var hatchedSub: String { t("your first task fed it. it lives in your notch now", "第一个任务喂饱了它，它现在住在你的刘海里") }
        static func level50Title(_ name: String) -> String { t("\(name) hit level 50 🌟", "\(name) 升到 50 级 🌟") }
        static func levelTitle(_ name: String, _ level: Int) -> String { t("\(name) hit level \(level) ✨", "\(name) 升到 \(level) 级 ✨") }
        static var sleepTitle: String { t("Letting your Mac sleep again", "让 Mac 恢复休眠") }
        static var sleepSub: String { t("battery got low, so keep awake turned itself off", "电量较低，保持唤醒已自动关闭") }
        static func diskTitle(_ free: String) -> String { t("SSD almost full, only \(free) left", "SSD 快满了，仅剩 \(free)") }
        static var diskSubCritical: String { t("Builds and agents will start failing soon", "构建和 Agent 很快会开始失败") }
        static var diskSubWarn: String { t("Agents' builds and caches can fill it quickly", "Agent 的构建与缓存很快就会填满") }
        static var memoryTitle: String { t("Your Mac is short of memory", "Mac 内存不足") }
        static var memorySub: String { t("Memory pressure is critical. Pause an agent or close a few apps", "内存压力很高，请暂停一个 Agent 或关闭部分应用") }
        static var dictationTitle: String { t("Dictation unavailable", "语音输入不可用") }
        static var copiedDictation: String { t("Copied your dictation", "已复制语音转写结果") }
        static func queuedFor(_ project: String) -> String { t("Queued for \(project). Sends when it finishes", "已为 \(project) 排队，完成后自动发送") }
        static var closedLidTitle: String { t("Closed lid is a go", "合盖运行已就绪") }
        static var closedLidSubHeld: String { t("close it whenever, your agents keep going", "随时合盖，Agent 会继续运行") }
        static var closedLidSubWake: String { t("whenever your Mac is kept awake, the lid can close too", "保持唤醒期间也可以合盖") }
        static var lidTipTitle: String { t("Close the lid, they keep going 🌙", "合盖后它们也会继续 🌙") }
        static var lidTipSub: String { t("your agents can work with the lid shut. tap to set it up", "合盖也能让 Agent 继续工作，点击设置") }
        static func noChanges(_ project: String) -> String { t("No uncommitted changes in \(project)", "\(project) 没有未提交的改动") }
        static func notGit(_ project: String) -> String { t("\(project) isn't a git repository", "\(project) 不是 git 仓库") }

        static func questionTitle(_ project: String) -> String { t("\(project) has a question 👀", "\(project) 有问题要问你 👀") }
        static func waitingTitle(_ project: String) -> String { t("\(project) is waiting on you ✨", "\(project) 在等你 ✨") }
        static func waitingSub(_ agent: String) -> String { t("\(agent) is all ears. tap to jump in", "\(agent) 正等着你，点击进入") }
        static func followUpSent(_ project: String) -> String { t("Sent your follow-up to \(project)", "已把追问发送给 \(project)") }
        static func nextPromptReady(_ project: String) -> String { t("\(project) is done and your next prompt is ready", "\(project) 已完成，下一条指令已备好") }
        static func stopped(_ project: String) -> String { t("\(project) stopped", "\(project) 已停止") }
        static func done(_ project: String) -> String { t("\(project) is done", "\(project) 已完成") }
        static func twoEditing(_ name: String) -> String { t("Two agents are editing \(name)", "两个 Agent 正在编辑 \(name)") }
        static func sentTo(_ project: String) -> String { t("Sent to \(project)", "已发送到 \(project)") }
        static func copiedPaste(_ project: String) -> String { t("Copied. Paste it into \(project)", "已复制，请粘贴到 \(project)") }
        static var accessibilityToPaste: String { t("Grant Accessibility in Settings to paste automatically", "在设置中授予辅助功能权限即可自动粘贴") }
        static func limitAt(_ agent: String, _ window: String, _ pct: Int) -> String { t("\(agent) \(window) limit at \(pct)%", "\(agent) \(window) 额度已用 \(pct)%") }
        static func resets(_ time: String) -> String { t("Resets \(time)", "\(time) 重置") }
        static func alternativeLeft(_ agent: String, _ pct: Int) -> String { t("\(agent) still has \(pct)% left, so send the next task there", "\(agent) 还有 \(pct)% 额度，可以把下一个任务发给它") }
        static func limitFullBy(_ agent: String, _ window: String, _ clock: String) -> String { t("\(agent) \(window) limit full by \(clock) at this pace", "\(agent) \(window) 额度按此速度约 \(clock) 用满") }
        static func contextFull(_ project: String, _ pct: Int) -> String { t("\(project) context is \(pct)% full", "\(project) 上下文已用 \(pct)%") }
        static var contextFresh: String { t("Consider starting a fresh chat", "建议开个新会话") }
        static func contextCopy(_ compact: String) -> String { t("Tap to copy \(compact), or start a fresh session", "点击复制 \(compact)，或开个新会话") }
        static func unusedWindow(_ pct: Int, _ agent: String, _ window: String) -> String { t("\(pct)% of \(agent)'s \(window) window unused", "\(agent) 的 \(window) 窗口还有 \(pct)% 未用") }
        static func unusedSub(_ reset: String) -> String { t("Resets \(reset). A good moment for tests, refactors or docs", "\(reset) 重置，适合补测试、重构或写文档") }
        static func digestTitle(_ context: String, _ count: Int) -> String { t("While you were in \(context): \(count) update\(count == 1 ? "" : "s")", "你在 \(context) 期间有 \(count) 条更新") }
        static func alertStuck(_ project: String) -> String { t("\(project) may be stuck", "\(project) 可能卡住了") }
        static func alertLooping(_ project: String) -> String { t("\(project) is going in circles", "\(project) 在反复循环") }
        static func alertFailing(_ project: String) -> String { t("\(project) keeps failing", "\(project) 反复失败") }
    }
}
