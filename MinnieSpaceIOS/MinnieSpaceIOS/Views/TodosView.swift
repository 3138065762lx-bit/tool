import SwiftUI

struct TodosView: View {
    @EnvironmentObject private var store: AppStore
    let notifications: NotificationServicing
    @State private var title = ""
    @State private var dueDate = Date()

    var body: some View {
        ScreenBackground {
            VStack(spacing: 16) {
                SectionTitle(text: "待办事项")

                MinnieCard {
                    VStack(spacing: 12) {
                        TextField("写下需要做的事情", text: $title)
                            .textFieldStyle(.roundedBorder)
                        DatePicker("提醒日期", selection: $dueDate, displayedComponents: [.date, .hourAndMinute])
                        Button("添加待办") {
                            addTodo()
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(MinnieTheme.primary)
                    }
                }

                ForEach(store.todos) { todo in
                    MinnieCard {
                        HStack(spacing: 12) {
                            Button {
                                store.toggleTodo(todo)
                            } label: {
                                Image(systemName: todo.isDone ? "checkmark.circle.fill" : "circle")
                                    .font(.title2)
                                    .foregroundStyle(MinnieTheme.primary)
                            }

                            VStack(alignment: .leading, spacing: 4) {
                                Text(todo.title)
                                    .strikethrough(todo.isDone)
                                    .font(.headline)
                                Text(todo.dueDate.formatted(date: .abbreviated, time: .shortened))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Button(role: .destructive) {
                                store.deleteTodo(todo)
                            } label: {
                                Image(systemName: "trash")
                            }
                        }
                    }
                }
            }
        }
    }

    private func addTodo() {
        let newTitle = title
        store.addTodo(title: newTitle, dueDate: dueDate)
        Task {
            await notifications.requestAuthorization()
            await notifications.scheduleTodoReminder(title: newTitle, dueDate: dueDate)
        }
        title = ""
        dueDate = Date()
    }
}

#Preview {
    TodosView(notifications: LocalNotificationService())
        .environmentObject(AppStore())
}
