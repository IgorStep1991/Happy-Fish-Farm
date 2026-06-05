import SwiftUI

struct AnalyticsView: View {
    @EnvironmentObject private var store: FarmStore

    private let tip = "Feed your fish regularly to maximize growth"

    var body: some View {
        ZStack {
            GradientBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Farm Analytics 📊")
                            .font(.largeTitle.weight(.regular))
                            .foregroundStyle(.white)
                            .lineLimit(2)
                            .minimumScaleFactor(0.72)
                        Text("Track your farm's performance")
                            .font(.body)
                            .foregroundStyle(.white.opacity(0.84))
                    }

                    metricCard
                    pondProfitCard
                    expenseBreakdownCard
                    tipCard
                }
                .padding(.horizontal, 28)
                .padding(.top, 24)
                .padding(.bottom, 28)
            }
        }
        .navigationBarHidden(true)
    }

    private var metricCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Total Farm Balance")
                .font(.headline)
                .foregroundStyle(FarmTheme.ink)
            Text(store.totalActiveBalance.signedText)
                .font(.system(size: 48, weight: .regular))
                .foregroundStyle(store.totalActiveBalance >= 0 ? FarmTheme.positive : FarmTheme.negative)
                .contentTransition(.numericText())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(24)
        .background(FarmTheme.card.opacity(0.92), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var pondProfitCard: some View {
        AnalyticsCard(title: "Pond Profits") {
            if store.ponds.isEmpty {
                ChartEmptyState(message: "Create ponds to see profit bars.")
            } else {
                PondProfitChart(ponds: Array(store.ponds.prefix(5)))
                    .frame(height: 230)
            }
        }
    }

    private var expenseBreakdownCard: some View {
        AnalyticsCard(title: "Expense Breakdown") {
            let data = expenseTotals
            if data.isEmpty {
                ChartEmptyState(message: "Add expenses to see the breakdown.")
            } else {
                VStack(spacing: 14) {
                    PieChart(slices: data.map { PieSlice(label: $0.key.rawValue, value: Double($0.value), color: color(for: $0.key)) })
                        .frame(height: 180)
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], alignment: .leading, spacing: 8) {
                        ForEach(ExpenseCategory.allCases) { category in
                            if let total = data[category], total > 0 {
                                Label("\(category.rawValue) \(total)", systemImage: "circle.fill")
                                    .font(.caption)
                                    .foregroundStyle(color(for: category))
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.7)
                            }
                        }
                    }
                }
            }
        }
    }

    private var tipCard: some View {
        HStack(alignment: .top, spacing: 16) {
            Text("💡")
                .font(.title2)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 8) {
                Text("Farm Tip")
                    .font(.headline)
                    .foregroundStyle(FarmTheme.ink)
                Text(tip)
                    .font(.body)
                    .foregroundStyle(FarmTheme.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer()
        }
        .padding(22)
        .background(Color.yellow.opacity(0.18), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Color.yellow, lineWidth: 1.5)
        )
    }

    private var expenseTotals: [ExpenseCategory: Int] {
        var totals: [ExpenseCategory: Int] = [:]
        for transaction in store.allActiveTransactions where transaction.kind == .expense {
            totals[transaction.category ?? .tankMaintenance, default: 0] += abs(transaction.amount)
        }
        return totals.filter { $0.value > 0 }
    }

    private func color(for category: ExpenseCategory) -> Color {
        switch category {
        case .food: Color(red: 0.00, green: 0.72, blue: 0.64)
        case .medicine: Color(red: 1.00, green: 0.83, blue: 0.05)
        case .equipment: Color(red: 0.29, green: 0.75, blue: 0.88)
        case .tankMaintenance: Color(red: 0.24, green: 0.52, blue: 1.00)
        }
    }
}

struct AnalyticsCard<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text(title)
                .font(.headline)
                .foregroundStyle(FarmTheme.ink)
            content
                .frame(maxWidth: .infinity)
        }
        .padding(24)
        .background(FarmTheme.card.opacity(0.92), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}

struct PondProfitChart: View {
    let ponds: [Pond]

    private var values: [Int] {
        ponds.map(\.activeBalance)
    }

    private var ticks: [Int] {
        let maximum = max(values.max() ?? 0, 0)
        let minimum = min(values.min() ?? 0, 0)
        let upper = niceAxisValue(max(maximum, 1))
        let lower = minimum < 0 ? -niceAxisValue(abs(minimum)) : 0

        if lower < 0 {
            let step = max(1, niceAxisValue(max(upper, abs(lower))) / 3)
            var output: [Int] = stride(from: lower, through: upper, by: step).map { $0 }
            if !output.contains(0) {
                output.append(0)
            }
            return output.sorted(by: >)
        }

        let step = max(1, upper / 3)
        return stride(from: upper, through: 0, by: -step).map { $0 }
    }

    private var minTick: Int {
        ticks.min() ?? 0
    }

    private var maxTick: Int {
        ticks.max() ?? 1
    }

    var body: some View {
        VStack(spacing: 8) {
            GeometryReader { proxy in
                let labelWidth: CGFloat = 30
                let bottomLabelHeight: CGFloat = 30
                let plot = CGRect(
                    x: labelWidth,
                    y: 4,
                    width: proxy.size.width - labelWidth,
                    height: proxy.size.height - bottomLabelHeight - 4
                )
                let zeroY = yPosition(for: 0, in: plot)

                ZStack(alignment: .topLeading) {
                    ForEach(ticks, id: \.self) { tick in
                        let y = yPosition(for: tick, in: plot)
                        Text("\(tick)")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .frame(width: labelWidth - 6, alignment: .trailing)
                            .position(x: (labelWidth - 6) / 2, y: y)

                        Path { path in
                            path.move(to: CGPoint(x: plot.minX, y: y))
                            path.addLine(to: CGPoint(x: plot.maxX, y: y))
                        }
                        .stroke(Color.gray.opacity(tick == 0 ? 0.45 : 0.18), style: StrokeStyle(lineWidth: tick == 0 ? 1.2 : 1, dash: tick == 0 ? [] : [3, 4]))
                    }

                    Path { path in
                        path.move(to: CGPoint(x: plot.minX, y: plot.minY))
                        path.addLine(to: CGPoint(x: plot.minX, y: plot.maxY))
                    }
                    .stroke(Color.gray.opacity(0.55), lineWidth: 1)

                    HStack(alignment: .top, spacing: 0) {
                        ForEach(ponds) { pond in
                            VStack(spacing: 7) {
                                ZStack(alignment: .top) {
                                    let bar = barFrame(for: pond.activeBalance, plot: plot, zeroY: zeroY)
                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                        .fill(Color(red: 0.23, green: 0.51, blue: 0.96))
                                        .frame(width: min(44, max(28, plot.width / CGFloat(max(ponds.count, 1)) * 0.42)), height: max(10, bar.height))
                                        .position(x: plot.width / CGFloat(max(ponds.count, 1)) / 2, y: bar.midY - plot.minY)
                                }
                                .frame(height: plot.height)

                                Text(pond.name)
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.58)
                                    .frame(height: bottomLabelHeight - 7)
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                    .frame(width: plot.width, height: proxy.size.height, alignment: .top)
                    .offset(x: plot.minX, y: plot.minY)
                }
            }
        }
        .accessibilityLabel("Pond profits chart")
    }

    private func yPosition(for value: Int, in plot: CGRect) -> CGFloat {
        let range = max(maxTick - minTick, 1)
        let ratio = CGFloat(value - minTick) / CGFloat(range)
        return plot.maxY - ratio * plot.height
    }

    private func barFrame(for value: Int, plot: CGRect, zeroY: CGFloat) -> CGRect {
        let valueY = yPosition(for: value, in: plot)
        if value >= 0 {
            return CGRect(x: 0, y: valueY, width: 0, height: zeroY - valueY)
        }
        return CGRect(x: 0, y: zeroY, width: 0, height: valueY - zeroY)
    }

    private func niceAxisValue(_ value: Int) -> Int {
        if value <= 4 { return 4 }
        if value <= 8 { return 8 }
        if value <= 12 { return 12 }
        let magnitude = pow(10.0, Double(String(value).count - 1))
        return Int(ceil(Double(value) / magnitude) * magnitude)
    }
}

struct PieSlice {
    let label: String
    let value: Double
    let color: Color
}

struct PieChart: View {
    let slices: [PieSlice]

    var body: some View {
        Canvas { context, size in
            let total = slices.reduce(0) { $0 + $1.value }
            var start = Angle.degrees(-90)
            let rect = CGRect(origin: .zero, size: size).insetBy(dx: 18, dy: 18)
            for slice in slices where total > 0 {
                let degrees = 360 * slice.value / total
                let end = start + .degrees(degrees)
                var path = Path()
                path.move(to: CGPoint(x: rect.midX, y: rect.midY))
                path.addArc(center: CGPoint(x: rect.midX, y: rect.midY), radius: min(rect.width, rect.height) / 2, startAngle: start, endAngle: end, clockwise: false)
                path.closeSubpath()
                context.fill(path, with: .color(slice.color))
                start = end
            }
        }
        .accessibilityLabel("Expense pie chart")
    }
}

struct ChartEmptyState: View {
    let message: String

    var body: some View {
        Text(message)
            .font(.body)
            .foregroundStyle(FarmTheme.muted)
            .frame(maxWidth: .infinity, minHeight: 160)
            .multilineTextAlignment(.center)
    }
}
