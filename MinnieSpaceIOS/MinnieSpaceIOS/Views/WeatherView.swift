import SwiftUI

struct WeatherView: View {
    @EnvironmentObject private var store: AppStore
    let agent: AgentServicing
    let weather: WeatherServicing
    @State private var isLoading = false

    var body: some View {
        ScreenBackground {
            VStack(spacing: 16) {
                SectionTitle(text: "天气")

                MinnieCard {
                    VStack(spacing: 12) {
                        Text("📍 \(store.weather.city)")
                            .font(.headline)
                        Text("\(store.weather.temperature)°")
                            .font(.system(size: 76, weight: .light))
                        Text(store.weather.condition)
                            .font(.title3.bold())
                        Button(isLoading ? "刷新中..." : "获取当地天气") {
                            Task { await refreshWeather() }
                        }
                        .disabled(isLoading)
                        .buttonStyle(.borderedProminent)
                        .tint(MinnieTheme.primary)
                    }
                    .frame(maxWidth: .infinity)
                }

                MinnieCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("未来三天")
                            .font(.headline)
                        ForEach(store.weather.forecast) { day in
                            HStack {
                                Text(day.day)
                                Spacer()
                                Text(day.condition)
                                Text("\(day.low)°-\(day.high)°")
                                    .bold()
                            }
                        }
                    }
                }

                AdviceBlock(title: "穿衣建议", text: store.weatherAdvice.clothing)
                AdviceBlock(title: "护肤建议", text: store.weatherAdvice.skincare)
                AdviceBlock(title: "温差建议", text: store.weatherAdvice.temperatureGap)
                AdviceBlock(title: "综合提醒", text: store.weatherAdvice.summary)
            }
        }
    }

    private func refreshWeather() async {
        isLoading = true
        defer { isLoading = false }
        if let snapshot = try? await weather.currentWeather() {
            store.weather = snapshot
            store.weatherAdvice = await agent.weatherAdvice(for: snapshot)
            store.save()
        }
    }
}

private struct AdviceBlock: View {
    let title: String
    let text: String

    var body: some View {
        MinnieCard {
            VStack(alignment: .leading, spacing: 8) {
                Text(title)
                    .font(.headline)
                Text(text)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

#Preview {
    WeatherView(agent: MockAgentService(), weather: MockWeatherService())
        .environmentObject(AppStore())
}
