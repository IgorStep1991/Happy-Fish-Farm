import SwiftUI

struct FarmView: View {
    @EnvironmentObject private var store: FarmStore
    @State private var isAddingPond = false

    var body: some View {
        ZStack {
            GradientBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    header

                    if store.isLoading {
                        ProgressView("Loading farm...")
                            .tint(.white)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity, minHeight: 260)
                    } else if store.ponds.isEmpty {
                        VStack(spacing: 28) {
                            Spacer(minLength: 70)
                            EmptyStateView(
                                emoji: "🏝️",
                                title: "Start Your First Pond",
                                message: "Create a pond and begin your fish farm journey"
                            )
                            PrimaryActionButton(title: "Create Pond", systemImage: "plus") {
                                isAddingPond = true
                            }
                            .frame(maxWidth: 240)
                            Spacer(minLength: 60)
                        }
                        .frame(maxWidth: .infinity, minHeight: 470)
                    } else {
                        LazyVStack(spacing: 24) {
                            ForEach(store.ponds) { pond in
                                NavigationLink(value: pond.id) {
                                    PondCard(pond: pond)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(.horizontal, 28)
                .padding(.top, 24)
                .padding(.bottom, 24)
            }
        }
        .navigationBarHidden(true)
        .navigationDestination(for: Pond.ID.self) { pondID in
            PondDetailView(pondID: pondID)
        }
        .sheet(isPresented: $isAddingPond) {
            AddPondSheet()
                .presentationDetents([.medium, .large])
        }
        .alert("Farm Error", isPresented: .constant(store.errorMessage != nil), actions: {
            Button("OK") { store.errorMessage = nil }
        }, message: {
            Text(store.errorMessage ?? "")
        })
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 8) {
                Text("My Fish Farm 🐟")
                    .font(.largeTitle.weight(.regular))
                    .foregroundStyle(.white)
                    .lineLimit(2)
                    .minimumScaleFactor(0.72)
                Text("Manage your ponds and watch them grow")
                    .font(.body)
                    .foregroundStyle(.white.opacity(0.84))
            }
            Spacer()
            Button {
                isAddingPond = true
            } label: {
                Image(systemName: "plus")
                    .font(.title2.weight(.medium))
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .background(FarmTheme.primary, in: Circle())
            }
            .accessibilityLabel("Add new pond")
        }
    }
}

struct PondCard: View {
    let pond: Pond

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .top) {
                Text(pond.name)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(FarmTheme.ink)
                    .lineLimit(2)
                    .minimumScaleFactor(0.82)
                Spacer()
                MoodBadge(balance: pond.activeBalance)
            }

            ZStack {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.91, green: 0.96, blue: 1.00),
                                Color(red: 0.83, green: 0.91, blue: 1.00)
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                Text(pond.kind.emoji)
                    .font(.system(size: 64))
                    .accessibilityLabel(pond.kind.displayName)
            }
            .frame(height: 108)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))

            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Fish Count")
                        .font(.subheadline)
                        .foregroundStyle(FarmTheme.muted)
                    Text("\(pond.activeFishes.count)")
                        .font(.title2.weight(.regular))
                        .foregroundStyle(FarmTheme.muted)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Balance")
                        .font(.subheadline)
                        .foregroundStyle(pond.activeBalance >= 0 ? FarmTheme.positive : FarmTheme.negative)
                    Text(pond.activeBalance.signedText)
                        .font(.title.weight(.regular))
                        .foregroundStyle(pond.activeBalance >= 0 ? FarmTheme.positive : FarmTheme.negative)
                }
            }
        }
        .padding(24)
        .background(FarmTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        .shadow(color: .black.opacity(0.16), radius: 18, y: 12)
        .accessibilityElement(children: .combine)
    }
}

struct MoodBadge: View {
    let balance: Int

    var body: some View {
        Image(systemName: icon)
            .font(.title3.weight(.bold))
            .foregroundStyle(.white)
            .frame(width: 56, height: 56)
            .background(color, in: Circle())
            .accessibilityLabel(accessibilityLabel)
    }

    private var icon: String {
        if balance > 0 { return "chart.line.uptrend.xyaxis" }
        if balance < 0 { return "chart.line.downtrend.xyaxis" }
        return "minus"
    }

    private var color: Color {
        if balance > 0 { return FarmTheme.positive }
        if balance < 0 { return FarmTheme.negative }
        return FarmTheme.warning
    }

    private var accessibilityLabel: String {
        if balance > 0 { return "Profitable pond" }
        if balance < 0 { return "Pond needs investment" }
        return "Neutral pond"
    }
}
