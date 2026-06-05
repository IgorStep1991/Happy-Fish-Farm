import SwiftUI

struct FishDetailView: View {
    @EnvironmentObject private var store: FarmStore
    let fishID: Fish.ID
    var isReadOnly: Bool
    @State private var activeSheet: FishActionSheet?

    var body: some View {
        ZStack {
            GradientBackground()
            if let fish = store.fish(with: fishID) {
                VStack(spacing: 0) {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 22) {
                            header(fish)
                            fishDetailsCard(fish)

                            if !isReadOnly {
                                Button {
                                    activeSheet = .status
                                } label: {
                                    Label("Update Fish Status", systemImage: "chart.bar")
                                        .font(.headline)
                                        .foregroundStyle(.white)
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 48)
                                        .background(.white.opacity(0.14), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                                .stroke(.white.opacity(0.42), lineWidth: 1)
                                        )
                                }
                                .accessibilityLabel("Update fish status")
                            }

                            Text("Transaction History")
                                .font(.headline)
                                .foregroundStyle(.white)

                            if fish.transactions.isEmpty {
                                Text("No transactions yet")
                                    .font(.body)
                                    .foregroundStyle(.white.opacity(0.76))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 42)
                            } else {
                                LazyVStack(spacing: 12) {
                                    ForEach(fish.transactions.sorted(by: { $0.date > $1.date })) { transaction in
                                        TransactionRow(transaction: transaction)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 24)
                        .padding(.top, 16)
                        .padding(.bottom, isReadOnly ? 24 : 112)
                    }

                    if !isReadOnly {
                        actionBar
                    }
                }
            } else {
                EmptyStateView(emoji: "🐟", title: "Fish Not Found", message: "Return to the farm and choose another fish.")
            }
        }
        .navigationBarBackButtonHidden()
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                BackButton()
            }
        }
        .sheet(item: $activeSheet) { sheet in
            switch sheet {
            case .income:
                TransactionSheet(mode: .income, fishID: fishID)
                    .presentationDetents([.medium, .large])
            case .expense:
                TransactionSheet(mode: .expense, fishID: fishID)
                    .presentationDetents([.medium, .large])
            case .status:
                StatusSheet(fishID: fishID)
                    .presentationDetents([.medium])
            }
        }
    }

    private func header(_ fish: Fish) -> some View {
        HStack(spacing: 18) {
            Text(fish.kind.emoji)
                .font(.system(size: 62))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(fish.name)
                    .font(.largeTitle.weight(.regular))
                    .foregroundStyle(.white)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
                Text(fish.balance.signedText)
                    .font(.title2)
                    .foregroundStyle(fish.balance >= 0 ? Color.green.opacity(0.82) : FarmTheme.negative)
            }
            Spacer()
        }
        .accessibilityElement(children: .combine)
    }

    private func fishDetailsCard(_ fish: Fish) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Fish Details")
                    .font(.headline)
                    .foregroundStyle(FarmTheme.ink)
                Spacer()
                Text(fish.status.emoji)
                    .font(.title3)
                    .accessibilityHidden(true)
            }

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], alignment: .leading, spacing: 12) {
                FishDetailMetric(title: "Pond", value: pondName(for: fish.id))
                FishDetailMetric(title: "Type", value: "\(fish.kind.emoji) \(fish.kind.displayName)")
                FishDetailMetric(title: "Status", value: fish.status.label)
                FishDetailMetric(title: "Stocked", value: DateFormatter.farmShortDate.string(from: fish.stockedAt))
                FishDetailMetric(title: "Starting", value: fish.startingBalance.signedText)
                FishDetailMetric(title: "Income", value: incomeTotal(for: fish).signedText, valueColor: FarmTheme.positive)
                FishDetailMetric(title: "Expense", value: expenseTotal(for: fish).signedText, valueColor: FarmTheme.negative)
                FishDetailMetric(title: "Balance", value: fish.balance.signedText, valueColor: fish.balance >= 0 ? FarmTheme.positive : FarmTheme.negative)
            }
        }
        .padding(18)
        .background(FarmTheme.card.opacity(0.94), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .accessibilityElement(children: .contain)
    }

    private func pondName(for fishID: Fish.ID) -> String {
        store.ponds.first { pond in
            pond.fishes.contains { $0.id == fishID }
        }?.name ?? "Unknown"
    }

    private func incomeTotal(for fish: Fish) -> Int {
        fish.transactions
            .filter { $0.amount > 0 }
            .reduce(0) { $0 + $1.amount }
    }

    private func expenseTotal(for fish: Fish) -> Int {
        fish.transactions
            .filter { $0.amount < 0 }
            .reduce(0) { $0 + $1.amount }
    }

    private var actionBar: some View {
        HStack(spacing: 12) {
            Button {
                activeSheet = .income
            } label: {
                Label("Income", systemImage: "dollarsign.circle")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .background(FarmTheme.positive, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            }
            .accessibilityLabel("Add income")

            Button {
                activeSheet = .expense
            } label: {
                Label("Expense", systemImage: "banknote")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .background(FarmTheme.negative, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            }
            .accessibilityLabel("Add expense")
        }
        .padding(.horizontal, 24)
        .padding(.top, 14)
        .padding(.bottom, 14)
        .background(.ultraThinMaterial)
    }
}

struct FishDetailMetric: View {
    let title: String
    let value: String
    var valueColor: Color = FarmTheme.ink

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundStyle(FarmTheme.muted)
                .lineLimit(1)
            Text(value)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(valueColor)
                .lineLimit(2)
                .minimumScaleFactor(0.72)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(FarmTheme.field.opacity(0.72), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

enum FishActionSheet: Identifiable {
    case income
    case expense
    case status

    var id: String {
        switch self {
        case .income: "income"
        case .expense: "expense"
        case .status: "status"
        }
    }
}

struct TransactionRow: View {
    let transaction: FishTransaction

    var body: some View {
        HStack(spacing: 14) {
            Text(transaction.kind.emoji)
                .font(.title2)
                .frame(width: 34)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 3) {
                Text(transaction.title)
                    .font(.headline)
                    .foregroundStyle(FarmTheme.ink)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
                Text(DateFormatter.farmShortDate.string(from: transaction.date))
                    .font(.caption)
                    .foregroundStyle(FarmTheme.muted)
            }
            Spacer()
            Text(transaction.amount.signedText)
                .font(.title3.weight(.semibold))
                .foregroundStyle(transaction.amount >= 0 ? FarmTheme.positive : FarmTheme.negative)
        }
        .padding(16)
        .background(FarmTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}
