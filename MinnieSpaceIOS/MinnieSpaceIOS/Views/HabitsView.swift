import PhotosUI
import SwiftUI

struct HabitsView: View {
    @EnvironmentObject private var store: AppStore
    let photoCheck: PhotoCheckServicing
    @State private var selectedTask: HabitTask?
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var resultMessage = ""

    var body: some View {
        ScreenBackground {
            VStack(spacing: 16) {
                SectionTitle(text: "每日打卡")

                if !resultMessage.isEmpty {
                    MinnieCard {
                        Text(resultMessage)
                            .font(.subheadline)
                    }
                }

                ForEach(store.habits) { habit in
                    MinnieCard {
                        HStack(spacing: 12) {
                            Image(systemName: habit.icon)
                                .font(.title2)
                                .foregroundStyle(MinnieTheme.primary)
                                .frame(width: 34)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(habit.title)
                                    .font(.headline)
                                Text(isDone(habit) ? "今天已完成" : habit.requiresPhoto ? "上传照片后由智能体判断" : "点击即可记录")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            if habit.requiresPhoto {
                                PhotosPicker(selection: $selectedPhoto, matching: .images) {
                                    Text(isDone(habit) ? "完成" : "上传")
                                }
                                .buttonStyle(.bordered)
                                .tint(MinnieTheme.primary)
                                .onTapGesture {
                                    selectedTask = habit
                                }
                            } else {
                                Button(isDone(habit) ? "完成" : "打卡") {
                                    store.markHabit(habit.id)
                                }
                                .buttonStyle(.borderedProminent)
                                .tint(MinnieTheme.primary)
                            }
                        }
                    }
                }
            }
        }
        .onChange(of: selectedPhoto) { _, newItem in
            guard let newItem, let selectedTask else { return }
            Task { await judgePhoto(item: newItem, task: selectedTask) }
        }
    }

    private func isDone(_ habit: HabitTask) -> Bool {
        habit.completedDates.contains(Date().dayKey)
    }

    private func judgePhoto(item: PhotosPickerItem, task: HabitTask) async {
        resultMessage = "等待智能体判断..."
        guard let data = try? await item.loadTransferable(type: Data.self) else {
            resultMessage = "照片读取失败，请重新选择。"
            return
        }
        let result = await photoCheck.judgeHabitPhoto(task: task, imageData: data)
        resultMessage = result.message
        if result.passed {
            store.markHabit(task.id)
        }
        selectedPhoto = nil
    }
}

#Preview {
    HabitsView(photoCheck: MockPhotoCheckService())
        .environmentObject(AppStore())
}
