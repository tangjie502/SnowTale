import Cocoa

// MARK: - 双主题定义（暖夜圣诞 / 瑞雪迎春）

enum AppTheme: String, CaseIterable {
    case christmas
    case spring

    var displayName: String {
        switch self {
        case .christmas: return "暖夜圣诞"
        case .spring:    return "瑞雪迎春"
        }
    }

    var shortLabel: String {
        switch self {
        case .christmas: return "❄️ 圣诞"
        case .spring:    return "🏮 春节"
        }
    }
}

// MARK: - 主题化文案表

enum ThemeStrings {
    static var appTitle: String {
        Cfg.isSpring ? "SnowTale · 瑞雪迎春" : "SnowTale"
    }

    static var heroTitle: String {
        Cfg.isSpring ? "🏮 SnowTale · 瑞雪迎春" : "🎄 SnowTale"
    }

    static var subtitle: String {
        Cfg.isSpring ? "红梅瑞雪 · 除夕迎春" : "暖夜圣诞 · 桌面飘雪"
    }

    static var buddyNames: [String] {
        Cfg.isSpring
            ? ["小醒狮", "福熊猫", "小金龙", "财神娃", "锦鲤宝", "小玉兔"]
            : ["小萌狗", "小企鹅", "小麋鹿", "姜饼人", "北极熊", "小精灵"]
    }

    static var buddyEmojis: [String] {
        Cfg.isSpring
            ? ["🦁", "🐼", "🐉", "🧧", "🎏", "🐰"]
            : ["🐶", "🐧", "🦌", "🧁", "🐻‍❄️", "🧝"]
    }

    static var garlandPresets: [String] {
        Cfg.isSpring
            ? ["中国红金", "宫灯琥珀", "桃花粉金", "翡翠玉金"]
            : ["经典", "暖光", "冰晶", "糖果"]
    }

    static var plowPresets: [String] {
        Cfg.isSpring
            ? ["朱砂金狮", "祥云玉狮", "锦鲤福车", "瑞雪花灯"]
            : ["经典黄", "圣诞红", "姜饼糖", "冰晶雪"]
    }

    // MARK: 顶部状态与统计
    static var statusSnowing: String {
        Cfg.isSpring ? "瑞雪迎春" : "正在飘雪"
    }

    static var statusPaused: String {
        Cfg.isSpring ? "已暂停瑞雪" : "已暂停飘雪"
    }

    static var statusHiddenFullscreen: String {
        "全屏中自动暂停"
    }

    static var statFlakesIcon: String {
        Cfg.isSpring ? "🌸" : "❄️"
    }

    static var statSnowmanIcon: String {
        Cfg.isSpring ? "🧧" : "⛄"
    }

    static var statPlowIcon: String {
        Cfg.isSpring ? "🦁" : "🚜"
    }

    // MARK: 四列快捷开关与动作条
    static var windowSnowToggle: String { "窗口积雪" }
    static var shakeSnowAction: String { "摇落积雪" }
    static var dockSnowToggle: String { "Dock 积雪" }

    static var burstActionIcon: String {
        Cfg.isSpring ? "🎆" : "🌨️"
    }

    static var burstActionTitle: String {
        Cfg.isSpring ? "放烟花" : "暴雪爆发"
    }

    static var autoPlowToggleIcon: String {
        Cfg.isSpring ? "🦁" : "🚜"
    }

    static var autoPlowToggleTitle: String {
        Cfg.isSpring ? "花车清雪" : "自动铲雪"
    }

    static var sweepNowActionIcon: String {
        Cfg.isSpring ? "🦁" : "🚜"
    }

    static var sweepNowActionTitle: String {
        Cfg.isSpring ? "花车巡游" : "立即铲雪"
    }

    static var snowballsToggleIcon: String {
        Cfg.isSpring ? "🧧" : "⛄"
    }

    static var snowballsToggleTitle: String {
        Cfg.isSpring ? "雪球福娃" : "雪球雪人"
    }

    static var buildSnowmanActionIcon: String {
        Cfg.isSpring ? "🧧" : "⛄"
    }

    static var buildSnowmanActionTitle: String {
        Cfg.isSpring ? "堆个福娃" : "堆个雪人"
    }

    // MARK: 八音盒卡片
    static var musicCardTitle: String {
        Cfg.isSpring ? "🏮 新春八音盒" : "🎵 圣诞八音盒"
    }

    static var musicCreditsTitle: String {
        Cfg.isSpring ? "关于曲库" : "鸣谢"
    }

    // MARK: 伙伴、巡游与盆景树卡片
    static var partyCardTitle: String {
        Cfg.isSpring ? "🧧 新春伙伴与装饰" : "🎅 圣诞伙伴与装饰"
    }

    static var flybyToggleTitle: String {
        Cfg.isSpring ? "定时附带财神爷" : "定时附带圣诞老人"
    }

    static var summonLeadButtonTitle: String {
        Cfg.isSpring ? "🧧 财神金龙驾临" : "🎅 圣诞老人驾临"
    }

    static var flySecondaryButtonTitle: String {
        Cfg.isSpring ? "🐉 放飞金龙" : "🦌 放飞"
    }

    static var jingleButtonTitle: String {
        Cfg.isSpring ? "🥁 锣鼓" : "🔔 铃"
    }

    static var treeTitle: String {
        Cfg.isSpring ? "🍊 金桔发财树" : "🎄 圣诞树"
    }

    static var addTreeButtonTitle: String {
        Cfg.isSpring ? "+ 加盆景" : "+ 加树"
    }

    static var buddyGroupPrefix: String {
        Cfg.isSpring ? "🏮 新春伙伴团" : "🐾 圣诞伙伴团"
    }

    static var buddyGroupHint: String {
        Cfg.isSpring
            ? "点 −/+ 选留加，拖拽甩飞撑油纸伞/吸侧壁"
            : "点 −/+ 选留加，拖拽甩飞开伞/吸侧壁"
    }

    // MARK: 天气、花车、宫灯与交互卡片
    static var weatherCardTitle: String {
        Cfg.isSpring ? "❄️ 瑞雪微调" : "🌨️ 天气微调"
    }

    static var plowCardTitle: String {
        Cfg.isSpring ? "🦁 新春花车与速度" : "🚜 铲雪车涂装与速度"
    }

    static var plowPreviewButtonTitle: String {
        Cfg.isSpring ? "调配实时巡游" : "调配实时出车"
    }

    static var plowSpeedTitle: String {
        Cfg.isSpring ? "花车速度" : "推车速度"
    }

    static var garlandCardTitle: String {
        Cfg.isSpring ? "🏮 顶部宫灯" : "✨ 顶部彩灯"
    }

    static var fireworkClickTitle: String {
        "🎆 点击桌面放烟花"
    }

    static var fireworkClickHint: String {
        "轻点桌面绽放新春烟花（不拦截其他应用）"
    }

    static var externalDisplayTitle: String {
        "外接屏同步"
    }

    static func externalDisplayStatus(extraCount: Int, enabled: Bool) -> String {
        if extraCount <= 0 { return "未检测到扩展屏" }
        return enabled ? "已同步 \(extraCount) 块扩展屏" : "仅主屏显示"
    }

    // MARK: 底栏与屏保
    static var screensaverButtonTitle: String {
        Cfg.isSpring ? "🏮 除夕屏保" : "🎄 圣诞屏保"
    }

    static var footerTip: String {
        Cfg.isSpring
            ? "叠三层雪球成福娃 · 点击醒狮/放烟花互动"
            : "拖动雪球叠三层可成雪人 · 点击小狗互动"
    }

    static var quickMenuPauseTitle: String {
        Cfg.isSpring ? "⏸ 暂停瑞雪" : "⏸ 暂停下雪"
    }

    static var quickMenuResumeTitle: String {
        Cfg.isSpring ? "▶ 继续瑞雪" : "▶ 继续下雪"
    }

    static var screensaverHint: String {
        "移动鼠标或按任意键返回桌面"
    }
}

// MARK: - 农历春节倒计时（基于系统 Calendar(identifier: .chinese)，跨年自适应）

enum LunarCountdown {
    private static let heavenlyStems = ["甲", "乙", "丙", "丁", "戊", "己", "庚", "辛", "壬", "癸"]
    private static let earthlyBranches = ["子", "丑", "寅", "卯", "辰", "巳", "午", "未", "申", "酉", "戌", "亥"]
    private static let zodiacAnimals = ["鼠", "牛", "虎", "兔", "龙", "蛇", "马", "羊", "猴", "鸡", "狗", "猪"]
    private static let lunarMonths = ["正", "二", "三", "四", "五", "六", "七", "八", "九", "十", "冬", "腊"]
    private static let lunarDays = [
        "初一", "初二", "初三", "初四", "初五", "初六", "初七", "初八", "初九", "初十",
        "十一", "十二", "十三", "十四", "十五", "十六", "十七", "十八", "十九", "二十",
        "廿一", "廿二", "廿三", "廿四", "廿五", "廿六", "廿七", "廿八", "廿九", "三十",
    ]

    /// 根据农历六十甲子年序号 (1...60) 返回如 "丁未羊年"
    static func ganZhiZodiac(cycleYear: Int) -> String {
        let idx = max(0, cycleYear - 1)
        let stem = heavenlyStems[idx % 10]
        let branch = earthlyBranches[idx % 12]
        let zodiac = zodiacAnimals[idx % 12]
        return "\(stem)\(branch)\(zodiac)年"
    }

    /// 格式化农历日期（例如 "丙午年十一月初三" 或 "闰六月十五"）
    static func lunarDateString(for date: Date, timeZone: TimeZone = .current) -> String {
        var chinese = Calendar(identifier: .chinese)
        chinese.timeZone = timeZone
        let c = chinese.dateComponents([.year, .month, .day], from: date)
        let y = c.year ?? 1
        let m = max(1, min(12, c.month ?? 1))
        let d = max(1, min(30, c.day ?? 1))
        let isLeap = c.isLeapMonth ?? false
        let stem = heavenlyStems[(max(0, y - 1)) % 10]
        let branch = earthlyBranches[(max(0, y - 1)) % 12]
        let monthStr = (isLeap ? "闰" : "") + lunarMonths[m - 1] + "月"
        let dayStr = lunarDays[d - 1]
        return "农历\(stem)\(branch)年\(monthStr)\(dayStr)"
    }

    /// 返回适用于除夕/春节屏保与面板的节日徽章文案及副标题
    static func springFestivalStatus(now: Date = Date()) -> (pillText: String, subText: String) {
        let tz = TimeZone.current
        var gregorian = Calendar(identifier: .gregorian)
        gregorian.timeZone = tz
        var chinese = Calendar(identifier: .chinese)
        chinese.timeZone = tz

        let todayStart = gregorian.startOfDay(for: now)
        let todayComps = chinese.dateComponents([.era, .year, .month, .day], from: todayStart)
        let todayLunarDesc = lunarDateString(for: todayStart, timeZone: tz)

        // 1. 判定除夕：明天的农历为非闰正月初一（自动兼容腊月二十九 / 腊月三十）
        if let tomorrow = gregorian.date(byAdding: .day, value: 1, to: todayStart) {
            let tComps = chinese.dateComponents([.year, .month, .day], from: tomorrow)
            if tComps.month == 1, tComps.day == 1, (tComps.isLeapMonth ?? false) == false {
                let nextYearLabel = ganZhiZodiac(cycleYear: tComps.year ?? 1)
                return (
                    pillText: "🏮 除夕守岁 · 喜迎\(nextYearLabel)",
                    subText: "\(todayLunarDesc) · 万家灯火辞旧岁，瑞雪梅香迎新春"
                )
            }
        }

        // 2. 判定正月初一至正月十五（春节 & 元宵节）
        if todayComps.month == 1, (todayComps.isLeapMonth ?? false) == false, let day = todayComps.day, (1...15).contains(day) {
            let curYearLabel = ganZhiZodiac(cycleYear: todayComps.year ?? 1)
            if day == 1 {
                return (
                    pillText: "🏮 \(curYearLabel)春节快乐 · 正月初一",
                    subText: "岁朝瑞雪 · 恭贺新禧 · 万事顺遂"
                )
            } else if day == 15 {
                return (
                    pillText: "🏮 元宵佳节快乐 · 正月十五",
                    subText: "\(curYearLabel) · 花好月圆 · 灯火良宵"
                )
            } else {
                let dayName = lunarDays[day - 1]
                return (
                    pillText: "🏮 \(curYearLabel)新春 · 正月\(dayName)",
                    subText: "喜庆盈门 · 吉祥如意 · 岁岁平安"
                )
            }
        }

        // 3. 其余日期：精确计算距离下一个农历正月初一的天数
        if let (nextDate, nextCycleYear) = nextLunarNewYear(after: todayStart, gregorian: gregorian, chinese: chinese),
           let days = gregorian.dateComponents([.day], from: todayStart, to: nextDate).day, days > 0 {
            let nextYearLabel = ganZhiZodiac(cycleYear: nextCycleYear)
            return (
                pillText: "🏮 距离\(nextYearLabel)春节还有 \(days) 天",
                subText: "\(todayLunarDesc) · 瑞雪红梅迎新春"
            )
        }

        return (
            pillText: "🏮 瑞雪迎春 · SnowTale",
            subText: "\(todayLunarDesc) · 恭贺新禧"
        )
    }

    private static func nextLunarNewYear(after todayStart: Date, gregorian: Calendar, chinese: Calendar) -> (Date, Int)? {
        let cur = chinese.dateComponents([.era, .year], from: todayStart)
        guard let era = cur.era, let year = cur.year else { return nil }

        // 先尝试当年与下一年（处理六十甲子进位：第 60 年的次年为 era + 1, year = 1）
        let candidates: [(Int, Int)] = [
            (era, year),
            year < 60 ? (era, year + 1) : (era + 1, 1),
            year < 59 ? (era, year + 2) : (era + 1, (year + 2) - 60),
        ]
        for (e, y) in candidates {
            var target = DateComponents()
            target.era = e
            target.year = y
            target.month = 1
            target.day = 1
            target.isLeapMonth = false
            if let d = chinese.date(from: target) {
                let dayStart = gregorian.startOfDay(for: d)
                if dayStart > todayStart {
                    return (dayStart, y)
                }
            }
        }

        // 兜底前向扫描（至多 400 天，确保极端时区边界下依然准确）
        for offset in 1...400 {
            if let d = gregorian.date(byAdding: .day, value: offset, to: todayStart) {
                let c = chinese.dateComponents([.year, .month, .day], from: d)
                if c.month == 1, c.day == 1, (c.isLeapMonth ?? false) == false {
                    return (d, c.year ?? 1)
                }
            }
        }
        return nil
    }
}
