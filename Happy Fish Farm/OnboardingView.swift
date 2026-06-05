import SwiftUI

struct OnboardingView: View {
    let onFinish: () -> Void
    @State private var page = 0

    private let pages = [
        OnboardingPage(emojis: "🐟 💰", title: "Feed Fish. Grow Wealth.", message: "Turn every pond into a thriving business"),
        OnboardingPage(emojis: "📊 🎯", title: "Every Fish Has Value", message: "Track income, expenses, and profit visually"),
        OnboardingPage(emojis: "🏝️ ✨", title: "Build Your Fish Empire", message: "Manage ponds, grow profits, optimize your farm"),
        OnboardingPage(emojis: "🎣 🐟 ⭐", title: "Your Farm Starts Today", message: "Launch your first pond and begin growing")
    ]

    var body: some View {
        ZStack {
            GradientBackground()
            VStack(spacing: 0) {
                TabView(selection: $page) {
                    ForEach(pages.indices, id: \.self) { index in
                        VStack(spacing: 26) {
                            Spacer()
                            Text(pages[index].emojis)
                                .font(.system(size: 78))
                                .minimumScaleFactor(0.75)
                                .accessibilityHidden(true)
                            Text(pages[index].title)
                                .font(.largeTitle.weight(.regular))
                                .foregroundStyle(.white)
                                .multilineTextAlignment(.center)
                                .lineLimit(3)
                                .minimumScaleFactor(0.76)
                                .padding(.horizontal, 34)
                            Text(pages[index].message)
                                .font(.title3)
                                .foregroundStyle(.white.opacity(0.9))
                                .multilineTextAlignment(.center)
                                .lineLimit(3)
                                .minimumScaleFactor(0.8)
                                .padding(.horizontal, 42)
                            Spacer()
                        }
                        .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .always))

                PrimaryActionButton(title: page == pages.count - 1 ? "Start Farming" : "Next", systemImage: "chevron.right") {
                    if page == pages.count - 1 {
                        onFinish()
                    } else {
                        withAnimation(.snappy) {
                            page += 1
                        }
                    }
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 18)

                Button("Skip", action: onFinish)
                    .font(.body)
                    .foregroundStyle(.white.opacity(0.9))
                    .padding(.bottom, 28)
                    .accessibilityLabel("Skip onboarding")
            }
            .padding(.top, 24)
        }
    }
}

private struct OnboardingPage {
    let emojis: String
    let title: String
    let message: String
}
