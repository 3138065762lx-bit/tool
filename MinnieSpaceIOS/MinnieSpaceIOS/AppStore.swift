import Foundation
import SwiftUI

@MainActor
final class AppStore: ObservableObject {
    @Published var relationshipStartDate: Date
    @Published var periodRecords: [PeriodRecord]
    @Published var habits: [HabitTask]
    @Published var todos: [TodoItem]
    @Published var weather: WeatherSnapshot
    @Published var careGuide: CareGuide
    @Published var weatherAdvice: WeatherAdvice
    @Published var encouragement: String

    private let storageKey = "minnie.native.state"
    private let calendar = Calendar.current

    init() {
        let defaultStart = Calendar.current.date(byAdding: .day, value: -520, to: Date()) ?? Date()
        relationshipStartDate = defaultStart
        periodRecords = []
        habits = HabitTask.defaults
        todos = [
            TodoItem(title: "写下今天最重要的小事", dueDate: Date()),
            TodoItem(title: "睡前给自己一句夸夸", dueDate: Date())
        ]
        weather = .mock
        careGuide = .mock
        weatherAdvice = .mock
        encouragement = "今天也很棒，慢慢来就很好。"
        load()
    }

    var relationshipDays: Int {
        let start = calendar.startOfDay(for: relationshipStartDate)
        let today = calendar.startOfDay(for: Date())
        return max(1, calendar.dateComponents([.day], from: start, to: today).day ?? 0)
    }

    var todayHabitCount: Int {
        let key = Date().dayKey
        return habits.filter { $0.completedDates.contains(key) }.count
    }

    var openTodoCount: Int {
        todos.filter { !$0.isDone }.count
    }

    var todayTodoCount: Int {
        todos.filter { calendar.isDateInToday($0.dueDate) && !$0.isDone }.count
    }

    var nextPeriodDate: Date? {
        guard let first = periodRecords.map(\.date).sorted().first else { return nil }
        var candidate = first
        while candidate < Date() {
            candidate = calendar.date(byAdding: .day, value: 28, to: candidate) ?? candidate
        }
        return candidate
    }

    func setRelationshipStartDate(_ date: Date) {
        relationshipStartDate = date
        save()
    }

    func togglePeriodDate(_ date: Date) {
        let start = calendar.startOfDay(for: date)
        if let index = periodRecords.firstIndex(where: { calendar.isDate($0.date, inSameDayAs: start) }) {
            periodRecords.remove(at: index)
        } else {
            periodRecords.append(PeriodRecord(date: start))
        }
        periodRecords.sort { $0.date < $1.date }
        save()
    }

    func markHabit(_ id: String, on date: Date = Date()) {
        guard let index = habits.firstIndex(where: { $0.id == id }) else { return }
        habits[index].completedDates.insert(date.dayKey)
        save()
    }

    func addTodo(title: String, dueDate: Date) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        todos.insert(TodoItem(title: trimmed, dueDate: dueDate), at: 0)
        save()
    }

    func toggleTodo(_ todo: TodoItem) {
        guard let index = todos.firstIndex(where: { $0.id == todo.id }) else { return }
        todos[index].isDone.toggle()
        save()
    }

    func deleteTodo(_ todo: TodoItem) {
        todos.removeAll { $0.id == todo.id }
        save()
    }

    func save() {
        let snapshot = StoredState(
            relationshipStartDate: relationshipStartDate,
            periodRecords: periodRecords,
            habits: habits,
            todos: todos,
            weather: weather,
            careGuide: careGuide,
            weatherAdvice: weatherAdvice,
            encouragement: encouragement
        )
        if let data = try? JSONEncoder().encode(snapshot) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    private func load() {
        guard
            let data = UserDefaults.standard.data(forKey: storageKey),
            let snapshot = try? JSONDecoder().decode(StoredState.self, from: data)
        else { return }
        relationshipStartDate = snapshot.relationshipStartDate
        periodRecords = snapshot.periodRecords
        habits = snapshot.habits
        todos = snapshot.todos
        weather = snapshot.weather
        careGuide = snapshot.careGuide
        weatherAdvice = snapshot.weatherAdvice
        encouragement = snapshot.encouragement
    }
}

private struct StoredState: Codable {
    var relationshipStartDate: Date
    var periodRecords: [PeriodRecord]
    var habits: [HabitTask]
    var todos: [TodoItem]
    var weather: WeatherSnapshot
    var careGuide: CareGuide
    var weatherAdvice: WeatherAdvice
    var encouragement: String
}
