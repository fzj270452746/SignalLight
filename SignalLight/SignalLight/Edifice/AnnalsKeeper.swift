//
//  AnnalsKeeper.swift
//  SignalLight
//
//  Score persistence and leaderboard management
//

import Foundation

// MARK: - Annals Keeper Protocol
protocol AnnalsKeeperDelegate: AnyObject {
    func annalsDidUpdate(forParadigm paradigm: ContestParadigm)
}

// MARK: - Annals Keeper (Score Manager)
final class AnnalsKeeper {

    static let sharedVault = AnnalsKeeper()

    weak var delegate: AnnalsKeeperDelegate?

    private let persistenceVessel = UserDefaults.standard
    private let maximumRecords = 100

    private init() {}

    // MARK: - Inscription Methods

    func inscribeRecord(_ record: LaureateRecord, forParadigm paradigm: ContestParadigm) {
        guard record.tally > 0 else { return }

        var existingRecords = retrieveRecords(forParadigm: paradigm)
        existingRecords.append(record)
        existingRecords.sort()

        if existingRecords.count > maximumRecords {
            existingRecords = Array(existingRecords.prefix(maximumRecords))
        }

        persistRecords(existingRecords, forParadigm: paradigm)
        delegate?.annalsDidUpdate(forParadigm: paradigm)
    }

    func retrieveRecords(forParadigm paradigm: ContestParadigm) -> [LaureateRecord] {
        guard let encodedData = persistenceVessel.data(forKey: paradigm.persistenceKey) else {
            return []
        }

        do {
            let decoder = JSONDecoder()
            return try decoder.decode([LaureateRecord].self, from: encodedData)
        } catch {
            return []
        }
    }

    func retrieveApexRecords(forParadigm paradigm: ContestParadigm, limit: Int = 10) -> [LaureateRecord] {
        let allRecords = retrieveRecords(forParadigm: paradigm)
        return Array(allRecords.prefix(limit))
    }

    func retrievePersonalBest(forParadigm paradigm: ContestParadigm) -> LaureateRecord? {
        return retrieveRecords(forParadigm: paradigm).first
    }

    func obliterateRecords(forParadigm paradigm: ContestParadigm) {
        persistenceVessel.removeObject(forKey: paradigm.persistenceKey)
        delegate?.annalsDidUpdate(forParadigm: paradigm)
    }

    func obliterateAllRecords() {
        ContestParadigm.allCases.forEach { obliterateRecords(forParadigm: $0) }
    }

    // MARK: - Private Persistence

    private func persistRecords(_ records: [LaureateRecord], forParadigm paradigm: ContestParadigm) {
        do {
            let encoder = JSONEncoder()
            let encodedData = try encoder.encode(records)
            persistenceVessel.set(encodedData, forKey: paradigm.persistenceKey)
        } catch {
            print("Failed to persist records: \(error)")
        }
    }
}
