import SwiftUI

enum MinnieTheme {
    static let primary = Color(red: 0.91, green: 0.37, blue: 0.52)
    static let softPink = Color(red: 1.0, green: 0.91, blue: 0.94)
    static let berry = Color(red: 0.37, green: 0.16, blue: 0.25)
    static let card = Color.white.opacity(0.88)
    static let background = LinearGradient(
        colors: [Color(red: 1.0, green: 0.97, blue: 0.98), Color(red: 1.0, green: 0.84, blue: 0.90)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

struct MinnieCard<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(MinnieTheme.card)
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .shadow(color: MinnieTheme.primary.opacity(0.14), radius: 18, x: 0, y: 10)
    }
}

struct ScreenBackground<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        ZStack {
            MinnieTheme.background.ignoresSafeArea()
            ScrollView {
                content
                    .padding(18)
            }
        }
        .foregroundStyle(MinnieTheme.berry)
    }
}

struct SectionTitle: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.title2.bold())
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}
