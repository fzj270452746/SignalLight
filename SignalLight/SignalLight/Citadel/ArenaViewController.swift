//
//  ArenaViewController.swift
//  SignalLight
//
//  Main gameplay view controller for both Challenge and Time modes
//

import UIKit

// MARK: - Arena View Controller
final class ArenaViewController: UIViewController {

    // MARK: - Visual Components

    private let gradientLayer: CAGradientLayer = {
        let layer = CAGradientLayer()
        layer.colors = [
            ChromaticEssence.twilightGradientStart.cgColor,
            ChromaticEssence.twilightGradientEnd.cgColor
        ]
        layer.locations = [0.0, 1.0]
        return layer
    }()

    private let topBarContainer: UIView = {
        let container = UIView()
        container.backgroundColor = ChromaticEssence.obsidianVeil.withAlphaComponent(0.8)
        container.layer.cornerRadius = 16
        container.translatesAutoresizingMaskIntoConstraints = false
        return container
    }()

    private let exitButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "xmark.circle.fill"), for: .normal)
        button.tintColor = ChromaticEssence.ivoryMist
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    private let modeLabel: UILabel = {
        let label = UILabel()
        label.font = TypographyArtifacts.compactLabel()
        label.textColor = ChromaticEssence.aurelianGlow
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let scoreContainerView: UIView = {
        let container = UIView()
        container.backgroundColor = ChromaticEssence.ivoryMist
        container.layer.cornerRadius = 20
        container.layer.shadowColor = UIColor.black.cgColor
        container.layer.shadowOffset = CGSize(width: 0, height: 4)
        container.layer.shadowRadius = 10
        container.layer.shadowOpacity = 0.3
        container.translatesAutoresizingMaskIntoConstraints = false
        return container
    }()

    private let scoreTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "SCORE"
        label.font = TypographyArtifacts.compactLabel()
        label.textColor = ChromaticEssence.slateEcho
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let scoreValueLabel: UILabel = {
        let label = UILabel()
        label.text = "0"
        label.font = TypographyArtifacts.numericalDisplay()
        label.textColor = ChromaticEssence.ebonyInk
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let signalTimerContainer: UIView = {
        let container = UIView()
        container.backgroundColor = ChromaticEssence.obsidianVeil.withAlphaComponent(0.6)
        container.layer.cornerRadius = 12
        container.translatesAutoresizingMaskIntoConstraints = false
        return container
    }()

    private let signalTimerLabel: UILabel = {
        let label = UILabel()
        label.text = "Signal: 0s"
        label.font = TypographyArtifacts.standardProse()
        label.textColor = ChromaticEssence.ivoryMist
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let gameTimerContainer: UIView = {
        let container = UIView()
        container.backgroundColor = ChromaticEssence.vermillionFlare.withAlphaComponent(0.8)
        container.layer.cornerRadius = 12
        container.translatesAutoresizingMaskIntoConstraints = false
        return container
    }()

    private let gameTimerLabel: UILabel = {
        let label = UILabel()
        label.text = "90s"
        label.font = TypographyArtifacts.prominentHeading()
        label.textColor = .white
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let beaconTriad: BeaconTriad = {
        let triad = BeaconTriad()
        triad.translatesAutoresizingMaskIntoConstraints = false
        return triad
    }()

    private let tileTableau: TileTableau = {
        let tableau = TileTableau()
        tableau.translatesAutoresizingMaskIntoConstraints = false
        return tableau
    }()

    // MARK: - Properties

    private let paradigm: ContestParadigm
    private var arbiter: ContestArbiter!
    private var hasStarted: Bool = false

    // MARK: - Initialization

    init(paradigm: ContestParadigm) {
        self.paradigm = paradigm
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        initializeArbiter()
        assembleVisualHierarchy()
        configureForParadigm()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientLayer.frame = view.bounds
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if !hasStarted {
            hasStarted = true
            presentCountdownThenStart()
        }
    }

    // MARK: - Initialization

    private func initializeArbiter() {
        arbiter = ContestArbiter(paradigm: paradigm)
        arbiter.delegate = self
    }

    // MARK: - Assembly

    private func assembleVisualHierarchy() {
        view.layer.insertSublayer(gradientLayer, at: 0)

        view.addSubview(topBarContainer)
        topBarContainer.addSubview(exitButton)
        topBarContainer.addSubview(modeLabel)

        view.addSubview(scoreContainerView)
        scoreContainerView.addSubview(scoreTitleLabel)
        scoreContainerView.addSubview(scoreValueLabel)

        view.addSubview(signalTimerContainer)
        signalTimerContainer.addSubview(signalTimerLabel)

        view.addSubview(gameTimerContainer)
        gameTimerContainer.addSubview(gameTimerLabel)

        view.addSubview(beaconTriad)
        view.addSubview(tileTableau)

        tileTableau.delegate = self
        exitButton.addTarget(self, action: #selector(handleExitTap), for: .touchUpInside)

        establishConstraints()
    }

    private func establishConstraints() {
        let padding = DimensionalSpectrum.screenPadding
        let isTimeMode = paradigm == .hourglass
        let compactSpacing: CGFloat = 8

        NSLayoutConstraint.activate([
            // Top bar
            topBarContainer.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 4),
            topBarContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: padding),
            topBarContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -padding),
            topBarContainer.heightAnchor.constraint(equalToConstant: 40),

            exitButton.leadingAnchor.constraint(equalTo: topBarContainer.leadingAnchor, constant: 12),
            exitButton.centerYAnchor.constraint(equalTo: topBarContainer.centerYAnchor),
            exitButton.widthAnchor.constraint(equalToConstant: 30),
            exitButton.heightAnchor.constraint(equalToConstant: 30),

            modeLabel.centerXAnchor.constraint(equalTo: topBarContainer.centerXAnchor),
            modeLabel.centerYAnchor.constraint(equalTo: topBarContainer.centerYAnchor),

            // Score container - reduced height
            scoreContainerView.topAnchor.constraint(equalTo: topBarContainer.bottomAnchor, constant: compactSpacing),
            scoreContainerView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            scoreContainerView.widthAnchor.constraint(equalToConstant: 120),
            scoreContainerView.heightAnchor.constraint(equalToConstant: 70),

            scoreTitleLabel.topAnchor.constraint(equalTo: scoreContainerView.topAnchor, constant: 8),
            scoreTitleLabel.centerXAnchor.constraint(equalTo: scoreContainerView.centerXAnchor),

            scoreValueLabel.topAnchor.constraint(equalTo: scoreTitleLabel.bottomAnchor, constant: 2),
            scoreValueLabel.centerXAnchor.constraint(equalTo: scoreContainerView.centerXAnchor),

            // Signal timer
            signalTimerContainer.topAnchor.constraint(equalTo: scoreContainerView.bottomAnchor, constant: compactSpacing),
            signalTimerContainer.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            signalTimerContainer.widthAnchor.constraint(equalToConstant: 110),
            signalTimerContainer.heightAnchor.constraint(equalToConstant: 28),

            signalTimerLabel.centerXAnchor.constraint(equalTo: signalTimerContainer.centerXAnchor),
            signalTimerLabel.centerYAnchor.constraint(equalTo: signalTimerContainer.centerYAnchor),

            // Beacon triad - reduced height
            beaconTriad.topAnchor.constraint(equalTo: signalTimerContainer.bottomAnchor, constant: compactSpacing),
            beaconTriad.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            beaconTriad.widthAnchor.constraint(equalToConstant: 200),
            beaconTriad.heightAnchor.constraint(equalToConstant: 65),

            // Tile tableau - constrained to fit within screen
            tileTableau.topAnchor.constraint(equalTo: beaconTriad.bottomAnchor, constant: compactSpacing),
            tileTableau.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: padding),
            tileTableau.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -padding),
            tileTableau.bottomAnchor.constraint(lessThanOrEqualTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -compactSpacing)
        ])

        // Make the grid square but respect the bottom constraint
        let squareConstraint = tileTableau.heightAnchor.constraint(equalTo: tileTableau.widthAnchor)
        squareConstraint.priority = .defaultHigh
        squareConstraint.isActive = true

        // Game timer constraints (only for time mode)
        if isTimeMode {
            NSLayoutConstraint.activate([
                gameTimerContainer.topAnchor.constraint(equalTo: topBarContainer.bottomAnchor, constant: compactSpacing),
                gameTimerContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -padding),
                gameTimerContainer.widthAnchor.constraint(equalToConstant: 60),
                gameTimerContainer.heightAnchor.constraint(equalToConstant: 36),

                gameTimerLabel.centerXAnchor.constraint(equalTo: gameTimerContainer.centerXAnchor),
                gameTimerLabel.centerYAnchor.constraint(equalTo: gameTimerContainer.centerYAnchor)
            ])
        }

        gameTimerContainer.isHidden = !isTimeMode
    }

    // MARK: - Configuration

    private func configureForParadigm() {
        modeLabel.text = paradigm.localizedTitle
        tileTableau.configureGrid(dimension: paradigm.matrixDimension)

        if paradigm == .hourglass {
            gameTimerLabel.text = "\(DimensionalSpectrum.timeModeLimit)s"
        }
    }

    // MARK: - Game Flow

    private func presentCountdownThenStart() {
        let countdownLabel = UILabel()
        countdownLabel.font = UIFont.systemFont(ofSize: 72, weight: .black)
        countdownLabel.textColor = ChromaticEssence.aurelianGlow
        countdownLabel.textAlignment = .center
        countdownLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(countdownLabel)

        NSLayoutConstraint.activate([
            countdownLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            countdownLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])

        var count = 3
        countdownLabel.text = "\(count)"

        Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] timer in
            count -= 1

            if count > 0 {
                countdownLabel.text = "\(count)"
                self?.animateCountdownPulse(countdownLabel)
            } else if count == 0 {
                countdownLabel.text = "GO!"
                self?.animateCountdownPulse(countdownLabel)
            } else {
                timer.invalidate()
                UIView.animate(withDuration: 0.3, animations: {
                    countdownLabel.alpha = 0
                }) { _ in
                    countdownLabel.removeFromSuperview()
                    self?.arbiter.commenceContest()
                }
            }
        }

        animateCountdownPulse(countdownLabel)
    }

    private func animateCountdownPulse(_ label: UILabel) {
        label.transform = CGAffineTransform(scaleX: 0.5, y: 0.5)
        label.alpha = 0

        UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.6, initialSpringVelocity: 0.8) {
            label.transform = .identity
            label.alpha = 1
        }
    }

    // MARK: - Actions

    @objc private func handleExitTap() {
        presentExitConfirmation()
    }

    private func presentExitConfirmation() {
        arbiter.pauseContest()

        let dialog = CeremoniousDialog()
        dialog.configure(
            heading: "Exit Game?",
            description: "Your progress will be lost.",
            edicts: [
                DialogEdict(inscription: "Continue", aesthetic: .jade) { [weak self] in
                    self?.arbiter.resumeContest()
                },
                DialogEdict(inscription: "Exit", aesthetic: .vermillion) { [weak self] in
                    self?.dismiss(animated: true)
                }
            ]
        )
        dialog.materialize(in: view)
    }

    private func presentGameOverDialog(score: Int, isNewRecord: Bool) {
        let dialog = CeremoniousDialog()
        dialog.configureForGameOver(
            score: score,
            isNewRecord: isNewRecord,
            onRetry: { [weak self] in
                self?.restartGame()
            },
            onExit: { [weak self] in
                self?.dismiss(animated: true)
            }
        )
        dialog.materialize(in: view)
    }

    private func restartGame() {
        hasStarted = false
        arbiter = ContestArbiter(paradigm: paradigm)
        arbiter.delegate = self

        scoreValueLabel.text = "0"
        signalTimerLabel.text = "Signal: 0s"
        beaconTriad.deactivateAll()

        if paradigm == .hourglass {
            gameTimerLabel.text = "\(DimensionalSpectrum.timeModeLimit)s"
        }

        tileTableau.configureGrid(dimension: paradigm.matrixDimension)

        presentCountdownThenStart()
    }

    // MARK: - Score Animation

    private func animateScoreChange() {
        UIView.animate(withDuration: DimensionalSpectrum.scorePulseDuration, animations: {
            self.scoreValueLabel.transform = CGAffineTransform(scaleX: 1.2, y: 1.2)
        }) { _ in
            UIView.animate(withDuration: DimensionalSpectrum.scorePulseDuration) {
                self.scoreValueLabel.transform = .identity
            }
        }
    }
}

// MARK: - TileTableauDelegate
extension ArenaViewController: TileTableauDelegate {

    func tableauDidSelectTile(_ tile: PorcelainTile, atPosition position: (row: Int, column: Int)) {
        let isCorrect = arbiter.processTileSelection(tile, atPosition: position)

        if isCorrect {
            tileTableau.animateCorrectSelection(atRow: position.row, column: position.column)
        } else {
            tileTableau.animateIncorrectSelection(atRow: position.row, column: position.column)
        }
    }
}

// MARK: - ContestArbiterDelegate
extension ArenaViewController: ContestArbiterDelegate {

    func arbiterDidUpdateScore(_ score: Int) {
        scoreValueLabel.text = "\(score)"
        animateScoreChange()
    }

    func arbiterDidUpdateSignal(_ signal: ChromaticSignal) {
        beaconTriad.terminateAllFlicker()
        beaconTriad.activateSignal(signal)
    }

    func arbiterDidUpdateSignalTimer(_ remainingSeconds: Int) {
        signalTimerLabel.text = "Signal: \(remainingSeconds)s"
    }

    func arbiterDidUpdateGameTimer(_ remainingSeconds: Int) {
        gameTimerLabel.text = "\(remainingSeconds)s"

        if remainingSeconds <= 10 {
            gameTimerContainer.backgroundColor = ChromaticEssence.crimsonBeacon.withAlphaComponent(0.9)

            UIView.animate(withDuration: 0.2, animations: {
                self.gameTimerLabel.transform = CGAffineTransform(scaleX: 1.1, y: 1.1)
            }) { _ in
                UIView.animate(withDuration: 0.2) {
                    self.gameTimerLabel.transform = .identity
                }
            }
        }
    }

    func arbiterDidRequestGridRefresh() {
        let matrix = arbiter.retrieveCurrentMatrix()
        tileTableau.animateFullRefresh { [weak self] in
            self?.tileTableau.populateWithTiles(matrix)
        }
    }

    func arbiterDidCommenceFlicker() {
        beaconTriad.commenceFlicker()
    }

    func arbiterDidConcludeContest(score: Int, isNewRecord: Bool) {
        tileTableau.setInteractionEnabled(false)
        presentGameOverDialog(score: score, isNewRecord: isNewRecord)
    }

    func arbiterDidStartContest() {
        let matrix = arbiter.retrieveCurrentMatrix()
        tileTableau.populateWithTiles(matrix)
        tileTableau.setInteractionEnabled(true)
        tileTableau.animateEntrance()
    }
}
