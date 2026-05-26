import Foundation

struct HabitTask: Identifiable, Codable, Equatable {
    var id: String
    var title: String
    var icon: String
    var requiresPhoto: Bool
    var completedDates: Set<String>

    static let defaults: [HabitTask] = [
        HabitTask(id: "water", title: "喝水", icon: "drop.fill", requiresPhoto: true, completedDates: []),
        HabitTask(id: "fruit", title: "吃水果", icon: "apple.logo", requiresPhoto: true, completedDates: []),
        HabitTask(id: "sleep", title: "睡觉时间", icon: "moon.zzz.fill", requiresPhoto: false, completedDates: []),
        HabitTask(id: "skin", title: "护肤", icon: "sparkles", requiresPhoto: true, completedDates: []),
        HabitTask(id: "sport", title: "运动", icon: "figure.run", requiresPhoto: true, completedDates: []),
        HabitTask(id: "stretch", title: "拉伸放松", icon: "figure.cooldown", requiresPhoto: true, completedDates: []),
        HabitTask(id: "study", title: "学习", icon: "book.fill", requiresPhoto: true, completedDates: [])
    ]
}

struct TodoItem: Identifiable, Codable, Equatable {
    var id: UUID
    var title: String
    var dueDate: Date
    var isDone: Bool

    init(id: UUID = UUID(), title: String, dueDate: Date, isDone: Bool = false) {
        self.id = id
        self.title = title
        self.dueDate = dueDate
        self.isDone = isDone
    }
}

struct PeriodRecord: Identifiable, Codable, Equatable {
    var id: UUID
    var date: Date

    init(id: UUID = UUID(), date: Date) {
        self.id = id
        self.date = Calendar.current.startOfDay(for: date)
    }
}

struct WeatherSnapshot: Codable, Equatable {
    var city: String
    var condition: String
    var temperature: Int
    var humidity: Int
    var wind: String
    var forecast: [DailyForecast]

    static let mock = WeatherSnapshot(
        city: "当前位置",
        condition: "多云",
        temperature: 29,
        humidity: 80,
        wind: "东南风 3级",
        forecast: [
            DailyForecast(day: "今天", condition: "多云", low: 23, high: 29),
            DailyForecast(day: "明天", condition: "小雨", low: 22, high: 28),
            DailyForecast(day: "后天", condition: "阴", low: 24, high: 30)
        ]
    )
}

struct DailyForecast: Identifiable, Codable, Equatable {
    var id: String { day }
    var day: String
    var condition: String
    var low: Int
    var high: Int
}

struct CareGuide: Codable, Equatable {
    var diet: String
    var exercise: String
    var body: String
    var emotion: String
    var avoid: String

    static let mock = CareGuide(
        diet: "温热饮食为主，多喝热水，少吃生冷。",
        exercise: "选择散步或轻柔拉伸，避免剧烈运动。",
        body: "注意腹部保暖，必要时使用热水袋。",
        emotion: "允许自己慢一点，听舒缓音乐放松。",
        avoid: "避免熬夜、冰饮、浓茶和过度疲劳。"
    )
}

struct WeatherAdvice: Codable, Equatable {
    var clothing: String
    var skincare: String
    var temperatureGap: String
    var summary: String

    static let mock = WeatherAdvice(
        clothing: "今天适合短袖加薄外套，室内空调环境注意保暖。",
        skincare: "湿度偏高，清爽保湿即可，外出仍要防晒。",
        temperatureGap: "早晚温差不大，但下雨前体感会闷。",
        summary: "带好雨具，保持好心情，今天也要被温柔照顾。"
    )
}

struct PhotoCheckResult: Codable, Equatable {
    var passed: Bool
    var message: String
}

extension Date {
    var dayKey: String {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: self)
    }
}
