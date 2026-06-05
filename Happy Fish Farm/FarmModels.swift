import Foundation
import SwiftUI

enum FishKind: String, CaseIterable, Codable, Identifiable {
    case blueFish
    case shrimp
    case crab
    case tropicalFish
    case puffer
    case lobster
    case octopus
    case squid
    case shell

    var id: String { rawValue }

    var emoji: String {
        switch self {
        case .blueFish: "🐟"
        case .shrimp: "🦐"
        case .crab: "🦀"
        case .tropicalFish: "🐠"
        case .puffer: "🐡"
        case .lobster: "🦞"
        case .octopus: "🐙"
        case .squid: "🦑"
        case .shell: "🐚"
        }
    }

    var displayName: String {
        switch self {
        case .blueFish: "Blue Fish"
        case .shrimp: "Shrimp"
        case .crab: "Crab"
        case .tropicalFish: "Tropical Fish"
        case .puffer: "Puffer"
        case .lobster: "Lobster"
        case .octopus: "Octopus"
        case .squid: "Squid"
        case .shell: "Shell"
        }
    }
}

enum FishStatus: String, CaseIterable, Codable, Identifiable {
    case active
    case sold
    case dead
    case meat

    var id: String { rawValue }

    var label: String {
        switch self {
        case .active: "Active"
        case .sold: "Sold"
        case .dead: "Dead"
        case .meat: "Meat"
        }
    }

    var emoji: String {
        switch self {
        case .active: "🐟"
        case .sold: "✅"
        case .dead: "💀"
        case .meat: "🍽️"
        }
    }
}

enum TransactionKind: String, Codable, CaseIterable, Identifiable {
    case income
    case expense
    case status

    var id: String { rawValue }

    var title: String {
        switch self {
        case .income: "Income"
        case .expense: "Expense"
        case .status: "Status"
        }
    }

    var emoji: String {
        switch self {
        case .income: "💰"
        case .expense: "💸"
        case .status: "📊"
        }
    }
}

enum ExpenseCategory: String, CaseIterable, Codable, Identifiable {
    case food = "Food"
    case medicine = "Medicine"
    case equipment = "Equipment"
    case tankMaintenance = "Tank Maintenance"

    var id: String { rawValue }
}

struct FishTransaction: Identifiable, Codable, Equatable {
    var id = UUID()
    var kind: TransactionKind
    var title: String
    var amount: Int
    var date: Date = .now
    var category: ExpenseCategory?
}

struct Fish: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String
    var kind: FishKind
    var stockedAt: Date = .now
    var startingBalance: Int = 0
    var status: FishStatus = .active
    var transactions: [FishTransaction] = []

    var balance: Int {
        startingBalance + transactions.reduce(0) { $0 + $1.amount }
    }

    var isArchived: Bool {
        status != .active
    }
}

struct Pond: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String
    var kind: FishKind
    var targetProfit: Int?
    var createdAt: Date = .now
    var fishes: [Fish] = []

    var activeFishes: [Fish] {
        fishes.filter { !$0.isArchived }
    }

    var archivedFishes: [Fish] {
        fishes.filter(\.isArchived)
    }

    var activeBalance: Int {
        activeFishes.reduce(0) { $0 + $1.balance }
    }

    var totalBalance: Int {
        fishes.reduce(0) { $0 + $1.balance }
    }
}

struct FarmSnapshot: Codable, Equatable {
    var ponds: [Pond] = []
}

extension Int {
    var signedText: String {
        if self > 0 { "+\(self)" } else { "\(self)" }
    }
}

extension DateFormatter {
    static let farmShortDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd.MM.yyyy"
        return formatter
    }()
}
