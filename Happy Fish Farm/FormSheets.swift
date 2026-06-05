import SwiftUI
import UIKit

struct AddPondSheet: View {
    @EnvironmentObject private var store: FarmStore
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var selectedKind: FishKind = .blueFish
    @State private var targetProfit = ""
    @State private var validationMessage: String?

    var body: some View {
        SheetContainer(title: "Add New Pond") {
            VStack(alignment: .leading, spacing: 20) {
                FarmTextField(title: "Pond Name", placeholder: "e.g., Main Pond", text: $name)

                FishKindPicker(selectedKind: $selectedKind, columns: 4)

                FarmTextField(title: "Target Profit (optional)", placeholder: "e.g., 5000", text: $targetProfit, keyboard: .numberPad)

                if let validationMessage {
                    ValidationLabel(message: validationMessage)
                }

                PrimaryActionButton(title: "Create Pond", systemImage: "externaldrive") {
                    createPond()
                }
                .padding(.top, 4)
            }
        }
    }

    private func createPond() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else {
            validationMessage = "Pond name is required."
            return
        }
        guard let target = optionalInt(targetProfit) else {
            validationMessage = "Target profit must be a whole number."
            return
        }
        store.createPond(name: trimmedName, kind: selectedKind, targetProfit: target)
        dismiss()
    }
}

struct AddFishSheet: View {
    @EnvironmentObject private var store: FarmStore
    @Environment(\.dismiss) private var dismiss
    let pondID: Pond.ID

    @State private var name = ""
    @State private var selectedKind: FishKind = .blueFish
    @State private var startingBalance = ""
    @State private var validationMessage: String?

    var body: some View {
        SheetContainer(title: "Add Fish to Pond") {
            VStack(alignment: .leading, spacing: 20) {
                FarmTextField(title: "Fish Name", placeholder: "e.g., Lucky", text: $name)

                FishKindPicker(selectedKind: $selectedKind, columns: 5)

                HStack {
                    DatePill(text: DateFormatter.farmShortDate.string(from: .now))
                    Spacer()
                    DatePill(text: Date.now.formatted(date: .omitted, time: .shortened))
                }

                StepperNumberField(title: "Starting Balance", valueText: $startingBalance, placeholder: "0")

                if let validationMessage {
                    ValidationLabel(message: validationMessage)
                }

                PrimaryActionButton(title: "Add to Pond", systemImage: "externaldrive") {
                    addFish()
                }
            }
        }
    }

    private func addFish() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else {
            validationMessage = "Fish name is required."
            return
        }
        guard let balance = intValue(startingBalance, defaultValue: 0) else {
            validationMessage = "Starting balance must be a whole number."
            return
        }
        store.addFish(to: pondID, name: trimmedName, kind: selectedKind, startingBalance: balance)
        dismiss()
    }
}

struct TransactionSheet: View {
    @EnvironmentObject private var store: FarmStore
    @Environment(\.dismiss) private var dismiss
    let mode: TransactionKind
    let fishID: Fish.ID

    @State private var amount = ""
    @State private var description = ""
    @State private var selectedIncome = "Sold Roe"
    @State private var selectedExpense: ExpenseCategory = .food
    @State private var validationMessage: String?

    private let incomeOptions = ["Sold Roe", "Prize Income", "Market Sale", "Breeding Fee"]

    var body: some View {
        SheetContainer(title: "\(mode.emoji) Add \(mode.title)") {
            VStack(alignment: .leading, spacing: 20) {
                StepperNumberField(title: "Amount", valueText: $amount, placeholder: "0")

                VStack(alignment: .leading, spacing: 10) {
                    Text("Quick Select")
                        .font(.subheadline)
                        .foregroundStyle(FarmTheme.muted)
                    quickSelect
                }

                FarmTextField(title: "Description", placeholder: defaultDescription, text: $description)

                if let validationMessage {
                    ValidationLabel(message: validationMessage)
                }

                PrimaryActionButton(title: "Save Transaction", systemImage: "externaldrive") {
                    save()
                }
                .padding(.top, 8)
            }
        }
        .onAppear {
            description = defaultDescription
        }
    }

    @ViewBuilder
    private var quickSelect: some View {
        if mode == .income {
            TwoColumnPicker(options: incomeOptions, selection: $selectedIncome) { value in
                description = value
            }
        } else {
            let values = ExpenseCategory.allCases
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(values) { category in
                    Button {
                        selectedExpense = category
                        description = category.rawValue
                    } label: {
                        Text(category.rawValue)
                            .font(.subheadline)
                            .lineLimit(1)
                            .minimumScaleFactor(0.72)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(selectedExpense == category ? Color.blue : FarmTheme.field, in: Capsule())
                            .foregroundStyle(selectedExpense == category ? .white : FarmTheme.ink)
                    }
                }
            }
        }
    }

    private var defaultDescription: String {
        mode == .income ? selectedIncome : selectedExpense.rawValue
    }

    private func save() {
        guard let rawAmount = intValue(amount, defaultValue: nil), rawAmount > 0 else {
            validationMessage = "Enter a positive whole number."
            return
        }
        let title = description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? defaultDescription : description
        let signedAmount = mode == .income ? rawAmount : -rawAmount
        let transaction = FishTransaction(
            kind: mode,
            title: title,
            amount: signedAmount,
            date: .now,
            category: mode == .expense ? selectedExpense : nil
        )
        store.addTransaction(to: fishID, transaction: transaction)
        dismiss()
    }
}

struct StatusSheet: View {
    @EnvironmentObject private var store: FarmStore
    @Environment(\.dismiss) private var dismiss
    let fishID: Fish.ID

    @State private var selectedStatus: FishStatus = .sold
    @State private var finalValue = ""
    @State private var validationMessage: String?

    private let statuses: [FishStatus] = [.sold, .dead, .meat]

    var body: some View {
        SheetContainer(title: "Update Fish Status") {
            VStack(alignment: .leading, spacing: 20) {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 10) {
                    ForEach(statuses) { status in
                        Button {
                            selectedStatus = status
                        } label: {
                            VStack(spacing: 7) {
                                Text(status.emoji)
                                    .font(.system(size: 34))
                                    .accessibilityHidden(true)
                                Text(status.label)
                                    .font(.subheadline.weight(.medium))
                                    .lineLimit(1)
                            }
                            .foregroundStyle(selectedStatus == status ? .white : FarmTheme.ink)
                            .frame(maxWidth: .infinity, minHeight: 86)
                            .background(selectedStatus == status ? Color.blue : FarmTheme.field, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                    }
                }

                StepperNumberField(title: "Final Value", valueText: $finalValue, placeholder: "Enter final value")

                if let validationMessage {
                    ValidationLabel(message: validationMessage)
                }

                PrimaryActionButton(title: "Save Changes", systemImage: "externaldrive") {
                    save()
                }
            }
        }
    }

    private func save() {
        guard let value = intValue(finalValue, defaultValue: 0) else {
            validationMessage = "Final value must be a whole number."
            return
        }
        store.updateFishStatus(fishID: fishID, status: selectedStatus, finalValue: value)
        dismiss()
    }
}

struct SheetContainer<Content: View>: View {
    @Environment(\.dismiss) private var dismiss
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    HStack {
                        Text(title)
                            .font(.title2.weight(.semibold))
                            .foregroundStyle(FarmTheme.ink)
                            .lineLimit(2)
                            .minimumScaleFactor(0.75)
                        Spacer()
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark")
                                .font(.title3.weight(.medium))
                                .foregroundStyle(Color(red: 0.55, green: 0.62, blue: 0.72))
                                .frame(width: 36, height: 36)
                        }
                        .accessibilityLabel("Close")
                    }
                    content
                }
                .padding(24)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(FarmTheme.card)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                    }
                }
            }
        }
    }
}

struct FarmTextField: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    var keyboard: UIKeyboardType = .default

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.subheadline)
                .foregroundStyle(FarmTheme.muted)
            TextField(placeholder, text: $text)
                .textInputAutocapitalization(.words)
                .keyboardType(keyboard)
                .padding(.horizontal, 16)
                .frame(height: 50)
                .background(FarmTheme.field, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(Color.blue.opacity(0.14), lineWidth: 1)
                )
        }
    }
}

struct StepperNumberField: View {
    let title: String
    @Binding var valueText: String
    let placeholder: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.subheadline)
                .foregroundStyle(FarmTheme.muted)
            HStack {
                TextField(placeholder, text: $valueText)
                    .keyboardType(.numberPad)
                HStack(spacing: 0) {
                    Button {
                        bump(-1)
                    } label: {
                        Image(systemName: "minus")
                            .frame(width: 42, height: 34)
                    }
                    Divider()
                        .frame(height: 20)
                    Button {
                        bump(1)
                    } label: {
                        Image(systemName: "plus")
                            .frame(width: 42, height: 34)
                    }
                }
                .foregroundStyle(FarmTheme.muted)
                .background(Color(.systemGray6), in: Capsule())
            }
            .padding(.horizontal, 16)
            .frame(height: 50)
            .background(FarmTheme.field, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(Color.blue.opacity(0.14), lineWidth: 1)
            )
        }
    }

    private func bump(_ delta: Int) {
        let current = Int(valueText) ?? 0
        valueText = "\(max(0, current + delta))"
    }
}

struct FishKindPicker: View {
    @Binding var selectedKind: FishKind
    let columns: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Fish Type")
                .font(.subheadline)
                .foregroundStyle(FarmTheme.muted)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: columns), spacing: 8) {
                ForEach(FishKind.allCases) { kind in
                    Button {
                        selectedKind = kind
                    } label: {
                        Text(kind.emoji)
                            .font(.system(size: 31))
                            .frame(maxWidth: .infinity)
                            .frame(height: 58)
                            .background(selectedKind == kind ? Color.blue : FarmTheme.field, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .accessibilityLabel(kind.displayName)
                }
            }
        }
    }
}

struct TwoColumnPicker: View {
    let options: [String]
    @Binding var selection: String
    let onSelect: (String) -> Void

    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
            ForEach(options, id: \.self) { option in
                Button {
                    selection = option
                    onSelect(option)
                } label: {
                    Text(option)
                        .font(.subheadline)
                        .lineLimit(1)
                        .minimumScaleFactor(0.72)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(selection == option ? Color.blue : FarmTheme.field, in: Capsule())
                        .foregroundStyle(selection == option ? .white : FarmTheme.ink)
                }
            }
        }
    }
}

struct DatePill: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.body)
            .foregroundStyle(FarmTheme.muted)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(Color(.systemGray6), in: Capsule())
    }
}

struct ValidationLabel: View {
    let message: String

    var body: some View {
        Label(message, systemImage: "exclamationmark.triangle.fill")
            .font(.footnote)
            .foregroundStyle(FarmTheme.negative)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityLabel("Validation error: \(message)")
    }
}

private func optionalInt(_ text: String) -> Int?? {
    let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !trimmed.isEmpty else { return .some(nil) }
    return Int(trimmed).map { .some($0) } ?? nil
}

private func intValue(_ text: String, defaultValue: Int?) -> Int? {
    let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.isEmpty { return defaultValue }
    return Int(trimmed)
}
