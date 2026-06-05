import SwiftUI

struct PondDetailView: View {
    @EnvironmentObject private var store: FarmStore
    let pondID: Pond.ID
    @State private var isAddingFish = false

    var body: some View {
        ZStack {
            GradientBackground()
            if let pond = store.pond(with: pondID) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        header(pond)
                        balanceCard(pond.activeBalance)

                        if pond.activeFishes.isEmpty {
                            VStack(spacing: 28) {
                                Spacer(minLength: 70)
                                EmptyStateView(
                                    emoji: pond.kind.emoji,
                                    title: "No Fish Yet",
                                    message: "Add your first fish to this pond"
                                )
                                Spacer(minLength: 40)
                            }
                            .frame(maxWidth: .infinity, minHeight: 360)
                        } else {
                            LazyVStack(spacing: 16) {
                                ForEach(pond.activeFishes) { fish in
                                    NavigationLink(value: FishRoute(id: fish.id)) {
                                        FishRowCard(fish: fish)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }

                        PrimaryActionButton(title: "Add Fish", systemImage: "plus") {
                            isAddingFish = true
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 16)
                    .padding(.bottom, 28)
                }
            } else {
                EmptyStateView(emoji: "🐟", title: "Pond Not Found", message: "Return to the farm and choose another pond.")
            }
        }
        .navigationBarBackButtonHidden()
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                BackButton()
            }
        }
        .navigationDestination(for: FishRoute.self) { route in
            FishDetailView(fishID: route.id, isReadOnly: false)
        }
        .sheet(isPresented: $isAddingFish) {
            AddFishSheet(pondID: pondID)
                .presentationDetents([.large])
        }
    }

    private func header(_ pond: Pond) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(pond.name)
                .font(.largeTitle.weight(.semibold))
                .foregroundStyle(.white)
                .lineLimit(2)
                .minimumScaleFactor(0.72)
            Text("\(pond.activeFishes.count) active fish")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.82))
        }
    }

    private func balanceCard(_ balance: Int) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Total Balance")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.86))
            Text(balance.signedText)
                .font(.largeTitle.weight(.regular))
                .foregroundStyle(balance >= 0 ? Color.green.opacity(0.85) : FarmTheme.negative)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(.white.opacity(0.18), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

struct FishRowCard: View {
    let fish: Fish

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            Text(fish.kind.emoji)
                .font(.system(size: 44))
                .frame(width: 52)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 7) {
                Text(fish.name)
                    .font(.headline)
                    .foregroundStyle(FarmTheme.ink)
                    .lineLimit(2)
                    .minimumScaleFactor(0.82)
                HStack(spacing: 8) {
                    Text(statusText)
                        .font(.caption)
                        .foregroundStyle(statusColor)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(statusColor.opacity(0.16), in: Capsule())
                }
                Text(fish.balance.signedText)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(fish.balance >= 0 ? FarmTheme.positive : FarmTheme.negative)
            }
            Spacer(minLength: 12)
            Text("🐟")
                .font(.body)
                .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(FarmTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: .black.opacity(0.12), radius: 10, y: 6)
        .accessibilityElement(children: .combine)
    }

    private var statusText: String {
        if fish.balance > 0 { return "Growing" }
        if fish.balance < 0 { return "Needs Investment" }
        return "Stable"
    }

    private var statusColor: Color {
        if fish.balance > 0 { return FarmTheme.positive }
        if fish.balance < 0 { return FarmTheme.negative }
        return FarmTheme.warning
    }
}

struct FishRoute: Hashable {
    let id: Fish.ID
}

struct BackButton: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Button {
            dismiss()
        } label: {
            Label("Back", systemImage: "chevron.left")
                .font(.body.weight(.semibold))
                .foregroundStyle(.white)
        }
        .accessibilityLabel("Back")
    }
}
