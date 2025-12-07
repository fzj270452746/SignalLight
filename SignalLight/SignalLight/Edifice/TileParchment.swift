//
//  TileParchment.swift
//  SignalLight
//
//  Core data models for the game
//

import Foundation

// MARK: - Chromatic Signal Enumeration
enum ChromaticSignal: String, CaseIterable {
    case crimson = "red"
    case amber = "yellow"
    case emerald = "green"
    case dormant = "normal"

    var assetDesignation: String {
        return rawValue
    }

    static var illuminatedVariants: [ChromaticSignal] {
        return [.crimson, .amber, .emerald]
    }

    static func stochasticSelection() -> ChromaticSignal {
        return illuminatedVariants.randomElement() ?? .crimson
    }
}

// MARK: - Tile Lineage (Suit Type)
enum TileLineage: String, CaseIterable {
    case dot = "yellow"      // Tong (Dots) - Yellow background
    case bamboo = "green"    // Tiao (Bamboo) - Green background
    case character = "red"   // Wan (Characters) - Red background

    var chromaticBinding: ChromaticSignal {
        switch self {
        case .dot: return .amber
        case .bamboo: return .emerald
        case .character: return .crimson
        }
    }

    var assetPrefix: String {
        return rawValue
    }
}

// MARK: - Porcelain Tile (Mahjong Tile Model)
struct PorcelainTile: Equatable, Hashable {
    let lineage: TileLineage
    let numericRank: Int

    var assetDesignation: String {
        return "\(lineage.assetPrefix)_\(numericRank)"
    }

    var chromaticBinding: ChromaticSignal {
        return lineage.chromaticBinding
    }

    static func stochasticGeneration() -> PorcelainTile {
        let lineage = TileLineage.allCases.randomElement() ?? .dot
        let rank = Int.random(in: 1...9)
        return PorcelainTile(lineage: lineage, numericRank: rank)
    }

    static func generateMatrix(dimensions: Int) -> [[PorcelainTile]] {
        var matrix: [[PorcelainTile]] = []
        for _ in 0..<dimensions {
            var row: [PorcelainTile] = []
            for _ in 0..<dimensions {
                row.append(stochasticGeneration())
            }
            matrix.append(row)
        }
        return matrix
    }
}

// MARK: - Contest Paradigm (Game Mode)
enum ContestParadigm: String, CaseIterable {
    case gauntlet = "challenge"  // Challenge mode
    case hourglass = "time"      // Time mode

    var matrixDimension: Int {
        switch self {
        case .gauntlet: return DimensionalSpectrum.challengeGridSize
        case .hourglass: return DimensionalSpectrum.timeGridSize
        }
    }

    var localizedTitle: String {
        switch self {
        case .gauntlet: return "Challenge Mode"
        case .hourglass: return "Time Mode"
        }
    }

    var persistenceKey: String {
        return "leaderboard_\(rawValue)"
    }
}

// MARK: - Laureate Record (Player Score)
struct LaureateRecord: Codable, Comparable {
    let cognomen: String
    let tally: Int
    let epochTimestamp: Date
    let paradigm: String

    static func < (lhs: LaureateRecord, rhs: LaureateRecord) -> Bool {
        return lhs.tally > rhs.tally // Higher score = better rank
    }

    init(cognomen: String = "Player", tally: Int, paradigm: ContestParadigm) {
        self.cognomen = cognomen
        self.tally = tally
        self.epochTimestamp = Date()
        self.paradigm = paradigm.rawValue
    }
}

// MARK: - Contest Chronicle (Game State)
struct ContestChronicle {
    var currentTally: Int = 0
    var paradigm: ContestParadigm
    var isActive: Bool = false
    var remainingEpoch: Int = 0
    var signalDuration: Int = 0
    var activeSignal: ChromaticSignal = .dormant
    var tileMatrix: [[PorcelainTile]] = []

    init(paradigm: ContestParadigm) {
        self.paradigm = paradigm
        self.tileMatrix = PorcelainTile.generateMatrix(dimensions: paradigm.matrixDimension)
        if paradigm == .hourglass {
            self.remainingEpoch = DimensionalSpectrum.timeModeLimit
        }
    }

    mutating func regenerateMatrix() {
        tileMatrix = PorcelainTile.generateMatrix(dimensions: paradigm.matrixDimension)
    }

    mutating func incrementTally() {
        currentTally += 1
    }

    mutating func decrementTally() {
        if currentTally > 0 {
            currentTally -= 1
        }
    }

    mutating func generateNewSignalDuration() {
        signalDuration = Int.random(in: DimensionalSpectrum.minimumSignalDuration...DimensionalSpectrum.maximumSignalDuration)
    }

    mutating func transitionSignal() {
        var candidates = ChromaticSignal.illuminatedVariants
        if let currentIndex = candidates.firstIndex(of: activeSignal) {
            candidates.remove(at: currentIndex)
        }
        activeSignal = candidates.randomElement() ?? .crimson
        generateNewSignalDuration()
    }
}
