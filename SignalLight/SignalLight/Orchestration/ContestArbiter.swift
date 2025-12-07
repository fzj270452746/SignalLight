//
//  ContestArbiter.swift
//  SignalLight
//
//  Game logic controller that manages game state
//

import Foundation

// MARK: - Contest Arbiter Delegate
protocol ContestArbiterDelegate: AnyObject {
    func arbiterDidUpdateScore(_ score: Int)
    func arbiterDidUpdateSignal(_ signal: ChromaticSignal)
    func arbiterDidUpdateSignalTimer(_ remainingSeconds: Int)
    func arbiterDidUpdateGameTimer(_ remainingSeconds: Int)
    func arbiterDidRequestGridRefresh()
    func arbiterDidCommenceFlicker()
    func arbiterDidConcludeContest(score: Int, isNewRecord: Bool)
    func arbiterDidStartContest()
}

// MARK: - Contest Arbiter (Game Logic Controller)
final class ContestArbiter {

    // MARK: - Properties

    weak var delegate: ContestArbiterDelegate?

    private(set) var chronicle: ContestChronicle
    private var signalCountdown: Timer?
    private var gameCountdown: Timer?
    private var remainingSignalTime: Int = 0
    private var isContestActive: Bool = false

    private let annalsKeeper = AnnalsKeeper.sharedVault

    // MARK: - Initialization

    init(paradigm: ContestParadigm) {
        self.chronicle = ContestChronicle(paradigm: paradigm)
    }

    // MARK: - Contest Lifecycle

    func commenceContest() {
        isContestActive = true
        chronicle = ContestChronicle(paradigm: chronicle.paradigm)
        chronicle.isActive = true

        delegate?.arbiterDidStartContest()
        delegate?.arbiterDidUpdateScore(chronicle.currentTally)

        initiateSignalSequence()

        if chronicle.paradigm == .hourglass {
            initiateGameCountdown()
        }
    }

    func terminateContest() {
        isContestActive = false
        chronicle.isActive = false

        signalCountdown?.invalidate()
        signalCountdown = nil
        gameCountdown?.invalidate()
        gameCountdown = nil

        let isNewRecord = checkForNewRecord()
        preserveScore()

        delegate?.arbiterDidConcludeContest(score: chronicle.currentTally, isNewRecord: isNewRecord)
    }

    func pauseContest() {
        signalCountdown?.invalidate()
        gameCountdown?.invalidate()
    }

    func resumeContest() {
        if isContestActive {
            startSignalTimer()
            if chronicle.paradigm == .hourglass {
                startGameTimer()
            }
        }
    }

    // MARK: - Tile Selection Handling

    func processTileSelection(_ tile: PorcelainTile, atPosition position: (row: Int, column: Int)) -> Bool {
        guard isContestActive else { return false }

        let isCorrectSelection = tile.chromaticBinding == chronicle.activeSignal

        if isCorrectSelection {
            handleCorrectSelection()
        } else {
            handleIncorrectSelection()
        }

        return isCorrectSelection
    }

    private func handleCorrectSelection() {
        chronicle.incrementTally()
        delegate?.arbiterDidUpdateScore(chronicle.currentTally)

        chronicle.regenerateMatrix()
        delegate?.arbiterDidRequestGridRefresh()
    }

    private func handleIncorrectSelection() {
        switch chronicle.paradigm {
        case .gauntlet:
            // Challenge mode: Game over on wrong selection
            terminateContest()
        case .hourglass:
            // Time mode: Deduct one point
            chronicle.decrementTally()
            delegate?.arbiterDidUpdateScore(chronicle.currentTally)
        }
    }

    // MARK: - Signal Management

    private func initiateSignalSequence() {
        chronicle.activeSignal = ChromaticSignal.stochasticSelection()
        chronicle.generateNewSignalDuration()
        remainingSignalTime = chronicle.signalDuration

        delegate?.arbiterDidUpdateSignal(chronicle.activeSignal)
        delegate?.arbiterDidUpdateSignalTimer(remainingSignalTime)

        startSignalTimer()
    }

    private func startSignalTimer() {
        signalCountdown?.invalidate()
        signalCountdown = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.processSignalTick()
        }
    }

    private func processSignalTick() {
        remainingSignalTime -= 1

        delegate?.arbiterDidUpdateSignalTimer(remainingSignalTime)

        if remainingSignalTime == DimensionalSpectrum.flickerThreshold {
            delegate?.arbiterDidCommenceFlicker()
        }

        if remainingSignalTime <= 0 {
            transitionToNextSignal()
        }
    }

    private func transitionToNextSignal() {
        signalCountdown?.invalidate()

        chronicle.transitionSignal()
        remainingSignalTime = chronicle.signalDuration

        delegate?.arbiterDidUpdateSignal(chronicle.activeSignal)
        delegate?.arbiterDidUpdateSignalTimer(remainingSignalTime)

        startSignalTimer()
    }

    // MARK: - Game Timer (Time Mode Only)

    private func initiateGameCountdown() {
        chronicle.remainingEpoch = DimensionalSpectrum.timeModeLimit
        delegate?.arbiterDidUpdateGameTimer(chronicle.remainingEpoch)
        startGameTimer()
    }

    private func startGameTimer() {
        gameCountdown?.invalidate()
        gameCountdown = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.processGameTick()
        }
    }

    private func processGameTick() {
        chronicle.remainingEpoch -= 1
        delegate?.arbiterDidUpdateGameTimer(chronicle.remainingEpoch)

        if chronicle.remainingEpoch <= 0 {
            terminateContest()
        }
    }

    // MARK: - Score Preservation

    private func preserveScore() {
        guard chronicle.currentTally > 0 else { return }

        let record = LaureateRecord(tally: chronicle.currentTally, paradigm: chronicle.paradigm)
        annalsKeeper.inscribeRecord(record, forParadigm: chronicle.paradigm)
    }

    private func checkForNewRecord() -> Bool {
        guard chronicle.currentTally > 0 else { return false }

        if let previousBest = annalsKeeper.retrievePersonalBest(forParadigm: chronicle.paradigm) {
            return chronicle.currentTally > previousBest.tally
        }
        return true
    }

    // MARK: - Accessors

    func retrieveCurrentMatrix() -> [[PorcelainTile]] {
        return chronicle.tileMatrix
    }

    func retrieveCurrentSignal() -> ChromaticSignal {
        return chronicle.activeSignal
    }

    func retrieveCurrentScore() -> Int {
        return chronicle.currentTally
    }
}
