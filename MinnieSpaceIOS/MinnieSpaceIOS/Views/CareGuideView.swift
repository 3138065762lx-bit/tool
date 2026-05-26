import SwiftUI

struct CareGuideView: View {
    @EnvironmentObject private var store: AppStore
    let agent: AgentServicing

    var body: some View {
        ScreenBackground {
            VStack(spacing: 16) {
                SectionTitle(text: "经期护理指南")
                GuideRow(title: "饮食", icon: "fork.knife", text: store.careGuide.diet)
                GuideRow(title: "运动", icon: "figure.walk", text: store.careGuide.exercise)
                GuideRow(title: "身体", icon: "heart.fill", text: store.careGuide.body)
                GuideRow(title: "情绪", icon: "sparkles", text: store.careGuide.emotion)
                GuideRow(title: "避免", icon: "exclamationmark.triangle.fill", text: store.careGuide.avoid)
            }
        }
        .task {
            store.careGuide = await agent.periodCareGuide(for: Date())
            store.save()
        }
    }
}

private struct GuideRow: View {
    let title: String
    let icon: String
    let text: String

    var body: some View {
        MinnieCard {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundStyle(MinnieTheme.primary)
                    .frame(width: 34)
                VStack(alignment: .leading, spacing: 6) {
                    Text(title)
                        .font(.headline)
                    Text(text)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
}

#Preview {
    CareGuideView(agent: MockAgentService())
        .environmentObject(AppStore())
}
