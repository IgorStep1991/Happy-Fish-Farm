import SwiftUI

enum FarmTheme {
    static let gradient = LinearGradient(
        colors: [
            Color(red: 0.30, green: 0.80, blue: 0.91),
            Color(red: 0.20, green: 0.52, blue: 1.00)
        ],
        startPoint: .top,
        endPoint: .bottom
    )

    static let card = Color(.systemBackground)
    static let softCard = Color(.secondarySystemBackground).opacity(0.88)
    static let field = Color(red: 0.92, green: 0.96, blue: 1.00)
    static let primary = Color(red: 0.07, green: 0.73, blue: 0.63)
    static let positive = Color(red: 0.00, green: 0.68, blue: 0.26)
    static let warning = Color(red: 1.00, green: 0.72, blue: 0.00)
    static let negative = Color(red: 1.00, green: 0.05, blue: 0.20)
    static let ink = Color(red: 0.08, green: 0.13, blue: 0.24)
    static let muted = Color(red: 0.29, green: 0.37, blue: 0.51)
}

struct GradientBackground: View {
    var body: some View {
        FarmTheme.gradient
            .ignoresSafeArea()
    }
}

struct PrimaryActionButton: View {
    let title: String
    let systemImage: String?
    let action: () -> Void
    var isDisabled = false

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: systemImage ?? "square")
                .labelStyle(.titleAndIcon)
                .font(.headline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(
                    LinearGradient(
                        colors: [Color(red: 0.34, green: 0.76, blue: 0.55), FarmTheme.primary],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .shadow(color: .black.opacity(0.18), radius: 10, y: 7)
        }
        .disabled(isDisabled)
        .opacity(isDisabled ? 0.55 : 1)
    }
}

struct EmptyStateView: View {
    let emoji: String
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: 14) {
            Text(emoji)
                .font(.system(size: 56))
                .accessibilityHidden(true)
            Text(title)
                .font(.title2.weight(.semibold))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
            Text(message)
                .font(.body)
                .foregroundStyle(.white.opacity(0.86))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 32)
    }
}
