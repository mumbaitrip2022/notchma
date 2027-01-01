import Foundation

/// The road from level 1 to 50: what each milestone unlocks and how the pet looks at a level.
enum PetLook {
    struct Unlock: Equatable {
        let level: Int
        let name: String        // "a wizard hat"
        let emoji: String
        var outfit: PetSprite.Outfit? = nil
        var gear: PetSprite.Gear = []
    }

    static let unlocks: [Unlock] = [
        Unlock(level: 3, name: "a sprout", emoji: "🌱", outfit: .sprout),
        Unlock(level: 6, name: "headphones", emoji: "🎧", outfit: .headphones),
        Unlock(level: 10, name: "the crown", emoji: "👑", outfit: .crown),
        Unlock(level: 15, name: "a little bow", emoji: "🎀", gear: .bow),
        Unlock(level: 20, name: "a wizard hat", emoji: "🪄", outfit: .wizard),
        Unlock(level: 25, name: "a halo", emoji: "😇", outfit: .halo),
        Unlock(level: 30, name: "rocket boots", emoji: "🚀", gear: .boots),
        Unlock(level: 35, name: "a sparkle trail", emoji: "✨", gear: .trail),
        Unlock(level: 40, name: "a glow up aura", emoji: "🌸", gear: .aura),
        Unlock(level: 45, name: "shooting stars", emoji: "🌠", gear: .shooting),
        Unlock(level: 50, name: "the golden crown", emoji: "🌟", outfit: .goldCrown, gear: .orbit),
    ]

    static let maxLevel = 50

    static func unlock(at level: Int) -> Unlock? { unlocks.first { $0.level == level } }
    static func next(after level: Int) -> Unlock? { unlocks.first { $0.level > level } }

    /// Everything extra the pet has at this level. They stack.
    static func gear(level: Int) -> PetSprite.Gear {
        unlocks.filter { $0.level <= level }.reduce(into: []) { $0.formUnion($1.gear) }
    }

    /// The hat you picked if it's unlocked, else the newest one.
    static func outfit(level: Int, wear: PetSprite.Outfit?) -> PetSprite.Outfit {
        if let w = wear, w.unlockLevel <= level { return w }
        return .forLevel(level)
    }

    /// Hats in the order you unlock them, "no hat" first.
    static let hats: [PetSprite.Outfit] = PetSprite.Outfit.allCases

    /// How big a level up party is: 0 at the start, 10 at level 50.
    static func tier(_ level: Int) -> Int { max(0, min(10, level / 5)) }

    /// The banner line for reaching a level.
    static func levelUpLine(_ level: Int) -> String {
        if level == maxLevel { return L10n.t("ASCENDED. golden crown and orbiting stars", "已封神！金色皇冠与环绕星辰") }
        if let u = unlock(at: level) {
            switch u.level {
            case 10: return L10n.t("unlocked the crown 👑 royalty behavior", "解锁皇冠 👑 皇室气质")
            case 25: return L10n.t("unlocked a halo 😇 an angel who ships", "解锁光环 😇 交付天使")
            case 30: return L10n.t("unlocked rocket boots 🚀 watch it hop", "解锁火箭靴 🚀 看它蹦跶")
            default: return L10n.t("unlocked \(u.localizedName) \(u.emoji)", "解锁 \(u.localizedName) \(u.emoji)")
            }
        }
        if let n = next(after: level) {
            let left = n.level - level
            return left == 1
                ? L10n.t("one more level to \(n.localizedName) \(n.emoji)", "再升 1 级解锁 \(n.localizedName) \(n.emoji)")
                : L10n.t("\(left) levels to \(n.localizedName) \(n.emoji)", "再升 \(left) 级解锁 \(n.localizedName) \(n.emoji)")
        }
        return L10n.t("past level 50. it's just showing off now ✨", "已过 50 级，纯粹是在炫耀 ✨")
    }

    /// The card's "what's next" line.
    static func nextLine(_ level: Int) -> String {
        if level == 0 { return L10n.Pet.nextEgg }
        guard let n = next(after: level) else { return L10n.Pet.nextMax }
        return L10n.Pet.nextUnlock(n.level, n.localizedName, n.emoji)
    }

    /// Streak days that get a banner.
    static let streakMilestones = [7, 14, 30, 50, 100, 200, 365]

    static func streakLine(_ days: Int) -> (title: String, sub: String) {
        switch days {
        case 7: return (L10n.t("one week streak 😎", "连续一周 😎"), L10n.t("shades on. it's that kind of week", "墨镜戴上，这周状态拉满"))
        case 14: return (L10n.t("two week streak 🔥", "连续两周 🔥"), L10n.t("the flame is alive now. keep it fed", "火苗燃起来了，继续投喂"))
        case 30: return (L10n.t("30 day streak ✨", "连续 30 天 ✨"), L10n.t("golden flame unlocked. that's a whole month", "金色火焰解锁，整整一个月"))
        case 50: return (L10n.t("50 day streak 🔥", "连续 50 天 🔥"), L10n.t("half a century of shipping days", "半个世纪的交付日"))
        case 100: return (L10n.t("100 day streak 💯", "连续 100 天 💯"), L10n.t("century club. it's doing its victory dance", "百日俱乐部，正在跳胜利之舞"))
        case 365: return (L10n.t("365 day streak 🎂", "连续 365 天 🎂"), L10n.t("a full year. you are the main character", "整整一年，你就是主角"))
        default: return (L10n.t("\(days) day streak 🔥", "连续 \(days) 天 🔥"), L10n.t("unreal consistency. keep going", "稳定得不可思议，继续加油"))
        }
    }
}


extension PetLook.Unlock {
    /// Chinese display name; English keeps the original name.
    var localizedName: String {
        switch level {
        case 3: return L10n.t(name, "小嫩芽")
        case 6: return L10n.t(name, "耳机")
        case 10: return L10n.t(name, "皇冠")
        case 15: return L10n.t(name, "小蝴蝶结")
        case 20: return L10n.t(name, "巫师帽")
        case 25: return L10n.t(name, "光环")
        case 30: return L10n.t(name, "火箭靴")
        case 35: return L10n.t(name, "闪光拖尾")
        case 40: return L10n.t(name, "闪耀气场")
        case 45: return L10n.t(name, "流星雨")
        case 50: return L10n.t(name, "黄金皇冠")
        default: return name
        }
    }
}
