import SwiftUI

@main
struct MinnieSpaceIOSApp: App {
    @StateObject private var store = AppStore()
    private let services = AppServices.mock

    var body: some Scene {
        WindowGroup {
            ContentView(services: services)
                .environmentObject(store)
        }
    }
}
