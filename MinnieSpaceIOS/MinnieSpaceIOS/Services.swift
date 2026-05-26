import Foundation
import PhotosUI
import SwiftUI
import UserNotifications

struct AppServices {
    var agent: AgentServicing
    var weather: WeatherServicing
    var notifications: NotificationServicing
    var photoCheck: PhotoCheckServicing

    static let mock = AppServices(
        agent: MockAgentService(),
        weather: MockWeatherService(),
        notifications: LocalNotificationService(),
        photoCheck: MockPhotoCheckService()
    )
}

protocol AgentServicing {
    func encouragement(for date: Date, relationshipDays: Int) async -> String
    func weatherAdvice(for weather: WeatherSnapshot) async -> WeatherAdvice
    func periodCareGuide(for date: Date) async -> CareGuide
}

protocol WeatherServicing {
    func currentWeather() async throws -> WeatherSnapshot
}

protocol NotificationServicing {
    func requestAuthorization() async
    func schedulePeriodReminder(on date: Date) async
    func scheduleTodoReminder(title: String, dueDate: Date) async
}

protocol PhotoCheckServicing {
    func judgeHabitPhoto(task: HabitTask, imageData: Data) async -> PhotoCheckResult
}

struct MockAgentService: AgentServicing {
    func encouragement(for date: Date, relationshipDays: Int) async -> String {
        let hour = Calendar.current.component(.hour, from: date)
        let timeText = hour < 12 ? "早上好" : hour < 18 ? "下午好" : "晚上好"
        return "\(timeText)，恋爱第 \(relationshipDays) 天。今天也要记得夸夸自己，你已经很棒了。"
    }

    func weatherAdvice(for weather: WeatherSnapshot) async -> WeatherAdvice {
        WeatherAdvice(
            clothing: "\(weather.city) \(weather.temperature)°，适合轻薄上衣，随身备一件薄外套。",
            skincare: "湿度 \(weather.humidity)%，清爽保湿即可，出门记得防晒。",
            temperatureGap: "未来三天温差温和，但雨天体感会偏闷。",
            summary: "带伞、喝水、保持好心情，今天也被温柔照顾。"
        )
    }

    func periodCareGuide(for date: Date) async -> CareGuide {
        CareGuide(
            diet: "多喝温水，可以选择红枣、热牛奶、温热汤粥。",
            exercise: "散步和轻柔拉伸即可，不要做高强度训练。",
            body: "注意腰腹保暖，早睡一点，身体会更舒服。",
            emotion: "情绪起伏是正常的，给自己多一点耐心。",
            avoid: "避免冰饮、熬夜、浓茶咖啡和长时间久坐。"
        )
    }
}

struct MockWeatherService: WeatherServicing {
    func currentWeather() async throws -> WeatherSnapshot {
        WeatherSnapshot.mock
    }
}

struct LocalNotificationService: NotificationServicing {
    func requestAuthorization() async {
        _ = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound])
    }

    func schedulePeriodReminder(on date: Date) async {
        await schedule(title: "米妮提醒", body: "预计 5 天后进入姨妈期，今天开始温柔照顾自己。", date: date)
    }

    func scheduleTodoReminder(title: String, dueDate: Date) async {
        await schedule(title: "待办提醒", body: title, date: dueDate)
    }

    private func schedule(title: String, body: String, date: Date) async {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)
        try? await UNUserNotificationCenter.current().add(request)
    }
}

struct MockPhotoCheckService: PhotoCheckServicing {
    func judgeHabitPhoto(task: HabitTask, imageData: Data) async -> PhotoCheckResult {
        PhotoCheckResult(passed: true, message: "\(task.title) 打卡照片已通过智能体 mock 判断。")
    }
}
