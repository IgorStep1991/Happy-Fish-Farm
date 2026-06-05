import SwiftUI

struct ArchiveView: View {
    @EnvironmentObject private var store: FarmStore

    var body: some View {
        ZStack {
            GradientBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Archive 📦")
                            .font(.largeTitle.weight(.regular))
                            .foregroundStyle(.white)
                        Text("Completed fish cycles")
                            .font(.body)
                            .foregroundStyle(.white.opacity(0.84))
                    }

                    if store.archivedFish.isEmpty {
                        EmptyStateView(
                            emoji: "📦",
                            title: "No Completed Fish Yet",
                            message: "Sold, dead, and meat-cycle fish will appear here."
                        )
                        .frame(maxWidth: .infinity, minHeight: 420)
                    } else {
                        LazyVStack(spacing: 12) {
                            ForEach(store.archivedFish, id: \.fish.id) { item in
                                NavigationLink(value: FishRoute(id: item.fish.id)) {
                                    ArchiveRow(pond: item.pond, fish: item.fish)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(.horizontal, 28)
                .padding(.top, 24)
                .padding(.bottom, 28)
            }
        }
        .navigationBarHidden(true)
        .navigationDestination(for: FishRoute.self) { route in
            FishDetailView(fishID: route.id, isReadOnly: true)
        }
    }
}

struct ArchiveRow: View {
    let pond: Pond
    let fish: Fish

    var body: some View {
        HStack(spacing: 16) {
            Text(fish.kind.emoji)
                .font(.system(size: 42))
                .frame(width: 48)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 5) {
                Text(fish.name)
                    .font(.headline)
                    .foregroundStyle(FarmTheme.ink)
                    .lineLimit(1)
                HStack(spacing: 6) {
                    Text(fish.status.emoji)
                        .accessibilityHidden(true)
                    Text(fish.status.label)
                    Text("•")
                    Text(pond.name)
                }
                .font(.caption)
                .foregroundStyle(FarmTheme.muted)
                .lineLimit(1)
                .minimumScaleFactor(0.74)
            }
            Spacer()
            Text(fish.balance.signedText)
                .font(.title2.weight(.regular))
                .foregroundStyle(fish.balance >= 0 ? FarmTheme.positive : FarmTheme.negative)
        }
        .padding(18)
        .background(FarmTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}
