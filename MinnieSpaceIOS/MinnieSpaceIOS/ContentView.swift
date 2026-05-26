import SwiftUI

struct ContentView: View {
    let services: AppServices

    var body: some View {
        TabView {
            HomeView(agent: services.agent)
                .tabItem { Label("首页", systemImage: "house.fill") }

            WeatherView(agent: services.agent, weather: services.weather)
                .tabItem { Label("天气", systemImage: "cloud.sun.fill") }

            PeriodView(notifications: services.notifications)
                .tabItem { Label("姨妈期", systemImage: "calendar") }

            CareGuideView(agent: services.agent)
                .tabItem { Label("护理", systemImage: "heart.text.square.fill") }

            HabitsView(photoCheck: services.photoCheck)
                .tabItem { Label("打卡", systemImage: "checkmark.seal.fill") }

            TodosView(notifications: services.notifications)
                .tabItem { Label("待办", systemImage: "checklist") }
        }
        .tint(MinnieTheme.primary)
    }
}

#Preview {
    ContentView(services: .mock)
        .environmentObject(AppStore())
}
