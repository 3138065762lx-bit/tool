import SwiftUI

struct PeriodView: View {
    @EnvironmentObject private var store: AppStore
    let notifications: NotificationServicing
    @State private var visibleMonth = Date()
    private let calendar = Calendar.current

    var body: some View {
        ScreenBackground {
            VStack(spacing: 16) {
                SectionTitle(text: "姨妈期")

                MinnieCard {
                    VStack(spacing: 14) {
                        HStack {
                            Button {
                                visibleMonth = calendar.date(byAdding: .month, value: -1, to: visibleMonth) ?? visibleMonth
                            } label: {
                                Image(systemName: "chevron.left")
                            }

                            Spacer()
                            Text(visibleMonth.formatted(.dateTime.year().month()))
                                .font(.headline)
                            Spacer()

                            Button {
                                visibleMonth = calendar.date(byAdding: .month, value: 1, to: visibleMonth) ?? visibleMonth
                            } label: {
                                Image(systemName: "chevron.right")
                            }
                        }

                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 10) {
                            ForEach(monthDays, id: \.self) { date in
                                Button {
                                    store.togglePeriodDate(date)
                                } label: {
                                    Text("\(calendar.component(.day, from: date))")
                                        .font(.subheadline.bold())
                                        .frame(width: 36, height: 36)
                                        .background(isMarked(date) ? MinnieTheme.primary : Color.clear)
                                        .foregroundStyle(isMarked(date) ? .white : MinnieTheme.berry)
                                        .clipShape(Circle())
                                }
                            }
                        }
                    }
                }

                MinnieCard {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("下次预测")
                            .font(.headline)
                        Text(nextPeriodText)
                        Button("开启提前 5 天提醒") {
                            Task { await scheduleReminder() }
                        }
                        .buttonStyle(.bordered)
                        .tint(MinnieTheme.primary)
                    }
                }

                MinnieCard {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("历史记录")
                            .font(.headline)
                        if store.periodRecords.isEmpty {
                            Text("点击日历日期来标记姨妈期。")
                                .foregroundStyle(.secondary)
                        } else {
                            ForEach(store.periodRecords) { record in
                                Text(record.date.formatted(date: .abbreviated, time: .omitted))
                            }
                        }
                    }
                }
            }
        }
    }

    private var monthDays: [Date] {
        guard
            let interval = calendar.dateInterval(of: .month, for: visibleMonth),
            let range = calendar.range(of: .day, in: .month, for: visibleMonth)
        else { return [] }
        return range.compactMap { day in
            calendar.date(byAdding: .day, value: day - 1, to: interval.start)
        }
    }

    private var nextPeriodText: String {
        guard let date = store.nextPeriodDate else { return "暂无预测，先标记一次姨妈期。" }
        return date.formatted(date: .complete, time: .omitted)
    }

    private func isMarked(_ date: Date) -> Bool {
        store.periodRecords.contains { calendar.isDate($0.date, inSameDayAs: date) }
    }

    private func scheduleReminder() async {
        guard let next = store.nextPeriodDate,
              let reminder = calendar.date(byAdding: .day, value: -5, to: next)
        else { return }
        await notifications.requestAuthorization()
        await notifications.schedulePeriodReminder(on: reminder)
    }
}

#Preview {
    PeriodView(notifications: LocalNotificationService())
        .environmentObject(AppStore())
}
