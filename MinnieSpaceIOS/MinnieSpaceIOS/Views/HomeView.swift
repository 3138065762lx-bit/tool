import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: AppStore
    let agent: AgentServicing
    @State private var isEditingStartDate = false

    var body: some View {
        ScreenBackground {
            VStack(spacing: 16) {
                SectionTitle(text: "米妮专属空间")

                MinnieCard {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("🎀 恋爱第 \(store.relationshipDays) 天")
                            .font(.largeTitle.bold())
                        Text(store.encouragement)
                            .font(.body)
                            .foregroundStyle(.secondary)
                        Button("选择恋爱开始日期") {
                            isEditingStartDate = true
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(MinnieTheme.primary)
                    }
                }

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                    SummaryCard(icon: "cloud.sun.fill", title: "天气", value: "\(store.weather.temperature)° \(store.weather.condition)")
                    SummaryCard(icon: "calendar", title: "下次经期", value: nextPeriodText)
                    SummaryCard(icon: "checkmark.seal.fill", title: "今日打卡", value: "\(store.todayHabitCount)/\(store.habits.count)")
                    SummaryCard(icon: "checklist", title: "待办事项", value: "\(store.openTodoCount) 项")
                }

                MinnieCard {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("今日小提醒")
                            .font(.headline)
                        Text("待办里今天有 \(store.todayTodoCount) 件事，先挑最轻松的一件开始吧。")
                    }
                }
            }
        }
        .sheet(isPresented: $isEditingStartDate) {
            NavigationStack {
                DatePicker("恋爱开始日期", selection: Binding(
                    get: { store.relationshipStartDate },
                    set: { store.setRelationshipStartDate($0) }
                ), displayedComponents: .date)
                .datePickerStyle(.graphical)
                .padding()
                .navigationTitle("设置恋爱天数")
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("完成") { isEditingStartDate = false }
                    }
                }
            }
            .presentationDetents([.medium, .large])
        }
        .task {
            store.encouragement = await agent.encouragement(for: Date(), relationshipDays: store.relationshipDays)
            store.save()
        }
    }

    private var nextPeriodText: String {
        guard let date = store.nextPeriodDate else { return "暂无数据" }
        return date.formatted(date: .abbreviated, time: .omitted)
    }
}

private struct SummaryCard: View {
    let icon: String
    let title: String
    let value: String

    var body: some View {
        MinnieCard {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title)
                    .foregroundStyle(MinnieTheme.primary)
                Text(title)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(value)
                    .font(.headline)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
        }
    }
}

#Preview {
    HomeView(agent: MockAgentService())
        .environmentObject(AppStore())
}
