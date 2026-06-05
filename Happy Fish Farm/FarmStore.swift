import Foundation
import Combine

@MainActor
final class FarmStore: ObservableObject {
    @Published private(set) var ponds: [Pond] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let persistence = FarmPersistence()

    var archivedFish: [(pond: Pond, fish: Fish)] {
        ponds.flatMap { pond in
            pond.archivedFishes.map { (pond, $0) }
        }
        .sorted { $0.fish.stockedAt > $1.fish.stockedAt }
    }

    var totalActiveBalance: Int {
        ponds.reduce(0) { $0 + $1.activeBalance }
    }

    var allActiveTransactions: [FishTransaction] {
        ponds.flatMap { pond in
            pond.activeFishes.flatMap(\.transactions)
        }
    }

    func load() async {
        isLoading = true
        defer { isLoading = false }

        do {
            let snapshot = try await persistence.load()
            ponds = snapshot.ponds
            errorMessage = nil
        } catch {
            errorMessage = "Your farm data could not be loaded. A fresh farm is ready."
            ponds = []
        }
    }

    func createPond(name: String, kind: FishKind, targetProfit: Int?) {
        ponds.append(Pond(name: name.trimmingCharacters(in: .whitespacesAndNewlines), kind: kind, targetProfit: targetProfit))
        save()
    }

    func addFish(to pondID: Pond.ID, name: String, kind: FishKind, startingBalance: Int) {
        guard let pondIndex = ponds.firstIndex(where: { $0.id == pondID }) else { return }
        let fish = Fish(
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            kind: kind,
            startingBalance: startingBalance
        )
        ponds[pondIndex].fishes.append(fish)
        save()
    }

    func addTransaction(to fishID: Fish.ID, transaction: FishTransaction) {
        guard let location = locateFish(fishID), ponds[location.pond].fishes[location.fish].status == .active else { return }
        ponds[location.pond].fishes[location.fish].transactions.append(transaction)
        save()
    }

    func updateFishStatus(fishID: Fish.ID, status: FishStatus, finalValue: Int) {
        guard status != .active, let location = locateFish(fishID) else { return }
        ponds[location.pond].fishes[location.fish].status = status
        ponds[location.pond].fishes[location.fish].transactions.append(
            FishTransaction(kind: .status, title: "\(status.label) final value", amount: finalValue, date: .now)
        )
        save()
    }

    func pond(with id: Pond.ID) -> Pond? {
        ponds.first { $0.id == id }
    }

    func fish(with id: Fish.ID) -> Fish? {
        ponds.flatMap(\.fishes).first { $0.id == id }
    }

    private func locateFish(_ fishID: Fish.ID) -> (pond: Int, fish: Int)? {
        for pondIndex in ponds.indices {
            if let fishIndex = ponds[pondIndex].fishes.firstIndex(where: { $0.id == fishID }) {
                return (pondIndex, fishIndex)
            }
        }
        return nil
    }

    private func save() {
        let snapshot = FarmSnapshot(ponds: ponds)
        Task {
            do {
                try await persistence.save(snapshot)
                errorMessage = nil
            } catch {
                errorMessage = "Changes could not be saved. Please try again."
            }
        }
    }
}

final class FarmPersistence {
    private let fileName = "farm-data.json"

    func load() async throws -> FarmSnapshot {
        let url = try dataURL()
        guard FileManager.default.fileExists(atPath: url.path) else {
            return FarmSnapshot()
        }
        let data = try Data(contentsOf: url)
        return try JSONDecoder.farm.decode(FarmSnapshot.self, from: data)
    }

    func save(_ snapshot: FarmSnapshot) async throws {
        let url = try dataURL()
        try FileManager.default.createDirectory(
            at: url.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        let data = try JSONEncoder.farm.encode(snapshot)
        try data.write(to: url, options: [.atomic])
    }

    private func dataURL() throws -> URL {
        let root = try FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        return root.appendingPathComponent("HappyFishFarm", isDirectory: true).appendingPathComponent(fileName)
    }
}

extension JSONEncoder {
    static let farm: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return encoder
    }()
}

extension JSONDecoder {
    static let farm: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()
}
