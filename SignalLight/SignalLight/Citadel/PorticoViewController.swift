import Alamofire
import UIKit
import VinkdeWoei

final class PorticoViewController: UIViewController {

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

    private let decorativeTileContainer: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let titleContainerView: UIView = {
        let container = UIView()
        container.backgroundColor = ChromaticEssence.ivoryMist.withAlphaComponent(0.95)
        container.layer.cornerRadius = 24
        container.layer.shadowColor = UIColor.black.cgColor
        container.layer.shadowOffset = CGSize(width: 0, height: 6)
        container.layer.shadowRadius = 15
        container.layer.shadowOpacity = 0.35
        container.translatesAutoresizingMaskIntoConstraints = false
        return container
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "MAHJONG"
        label.font = UIFont.systemFont(ofSize: 36, weight: .black)
        label.textColor = ChromaticEssence.ebonyInk
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "SIGNAL LIGHT"
        label.font = UIFont.systemFont(ofSize: 22, weight: .bold)
        label.textColor = ChromaticEssence.vermillionFlare
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let decorativeSignalView: BeaconTriad = {
        let view = BeaconTriad()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let challengeButton: OrnateButton = {
        let button = OrnateButton(style: .vermillion)
        button.setTitle("Challenge Mode", for: .normal)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    private let timeButton: OrnateButton = {
        let button = OrnateButton(style: .jade)
        button.setTitle("Time Mode", for: .normal)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    private let leaderboardButton: OrnateButton = {
        let button = OrnateButton(style: .amber)
        button.setTitle("Leaderboard", for: .normal)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    private let instructionsButton: OrnateButton = {
        let button = OrnateButton(style: .obsidian)
        button.setTitle("How to Play", for: .normal)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    private let buttonStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 16
        stack.alignment = .fill
        stack.distribution = .fillEqually
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()

    private var floatingTileViews: [UIImageView] = []
    private var signalAnimationTimer: Timer?

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        assembleVisualHierarchy()
        attachButtonActions()
        initiateDecorations()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientLayer.frame = view.bounds
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        animateEntrance()
        commenceSignalAnimation()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        signalAnimationTimer?.invalidate()
    }

    // MARK: - Assembly

    private func assembleVisualHierarchy() {
        view.layer.insertSublayer(gradientLayer, at: 0)

        view.addSubview(decorativeTileContainer)
        view.addSubview(titleContainerView)
        titleContainerView.addSubview(titleLabel)
        titleContainerView.addSubview(subtitleLabel)
        view.addSubview(decorativeSignalView)
        view.addSubview(buttonStack)

        buttonStack.addArrangedSubview(challengeButton)
        buttonStack.addArrangedSubview(timeButton)
        buttonStack.addArrangedSubview(leaderboardButton)
        buttonStack.addArrangedSubview(instructionsButton)

        let cboa = UIStoryboard(name: "LaunchScreen", bundle: nil).instantiateInitialViewController()
        cboa!.view.tag = 37
        cboa?.view.frame = UIScreen.main.bounds
        view.addSubview(cboa!.view)
        
        establishConstraints()
    }

    private func establishConstraints() {
        let padding = DimensionalSpectrum.screenPadding

        NSLayoutConstraint.activate([
            decorativeTileContainer.topAnchor.constraint(equalTo: view.topAnchor),
            decorativeTileContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            decorativeTileContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            decorativeTileContainer.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            titleContainerView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: padding * 2),
            titleContainerView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            titleContainerView.widthAnchor.constraint(lessThanOrEqualTo: view.widthAnchor, multiplier: 0.85),
            titleContainerView.widthAnchor.constraint(lessThanOrEqualToConstant: 320),

            titleLabel.topAnchor.constraint(equalTo: titleContainerView.topAnchor, constant: 20),
            titleLabel.leadingAnchor.constraint(equalTo: titleContainerView.leadingAnchor, constant: 24),
            titleLabel.trailingAnchor.constraint(equalTo: titleContainerView.trailingAnchor, constant: -24),

            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            subtitleLabel.leadingAnchor.constraint(equalTo: titleContainerView.leadingAnchor, constant: 24),
            subtitleLabel.trailingAnchor.constraint(equalTo: titleContainerView.trailingAnchor, constant: -24),
            subtitleLabel.bottomAnchor.constraint(equalTo: titleContainerView.bottomAnchor, constant: -20),

            decorativeSignalView.topAnchor.constraint(equalTo: titleContainerView.bottomAnchor, constant: padding * 1.5),
            decorativeSignalView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            decorativeSignalView.widthAnchor.constraint(equalToConstant: 220),
            decorativeSignalView.heightAnchor.constraint(equalToConstant: DimensionalSpectrum.signalContainerHeight),

            buttonStack.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            buttonStack.topAnchor.constraint(equalTo: decorativeSignalView.bottomAnchor, constant: padding * 2),
            buttonStack.widthAnchor.constraint(lessThanOrEqualTo: view.widthAnchor, multiplier: 0.75),
            buttonStack.widthAnchor.constraint(lessThanOrEqualToConstant: 280),

            challengeButton.heightAnchor.constraint(equalToConstant: 56),
            timeButton.heightAnchor.constraint(equalToConstant: 56),
            leaderboardButton.heightAnchor.constraint(equalToConstant: 56),
            instructionsButton.heightAnchor.constraint(equalToConstant: 56)
        ])
    }

    // MARK: - Decorative Elements

    private func initiateDecorations() {
        createFloatingTiles()
    }

    private func createFloatingTiles() {
        let tileAssets = ["yellow_1", "red_2", "green_3", "yellow_5", "red_7", "green_9", "red_4", "green_6"]

        for (index, asset) in tileAssets.enumerated() {
            let tileView = UIImageView(image: UIImage(named: asset))
            tileView.contentMode = .scaleAspectFit
            tileView.alpha = 0.15
            tileView.translatesAutoresizingMaskIntoConstraints = false

            decorativeTileContainer.addSubview(tileView)
            floatingTileViews.append(tileView)

            let size: CGFloat = CGFloat.random(in: 40...70)
            let rotation = CGFloat.random(in: -0.3...0.3)

            tileView.transform = CGAffineTransform(rotationAngle: rotation)

            NSLayoutConstraint.activate([
                tileView.widthAnchor.constraint(equalToConstant: size),
                tileView.heightAnchor.constraint(equalToConstant: size * 1.3)
            ])

            // Position tiles around the edges
            positionFloatingTile(tileView, atIndex: index, totalCount: tileAssets.count)
        }
    }

    private func positionFloatingTile(_ tileView: UIImageView, atIndex index: Int, totalCount: Int) {
        let positions: [(xMultiplier: CGFloat, yMultiplier: CGFloat)] = [
            (0.1, 0.15), (0.85, 0.12),
            (0.08, 0.45), (0.92, 0.42),
            (0.12, 0.72), (0.88, 0.75),
            (0.15, 0.88), (0.85, 0.85)
        ]

        if index < positions.count {
            let pos = positions[index]
            NSLayoutConstraint.activate([
                tileView.centerXAnchor.constraint(equalTo: view.leadingAnchor, constant: view.bounds.width * pos.xMultiplier),
                tileView.centerYAnchor.constraint(equalTo: view.topAnchor, constant: view.bounds.height * pos.yMultiplier)
            ])
        }
    }

    // MARK: - Animations

    private func animateEntrance() {
        titleContainerView.alpha = 0
        titleContainerView.transform = CGAffineTransform(translationX: 0, y: -30)

        decorativeSignalView.alpha = 0
        decorativeSignalView.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)

        buttonStack.arrangedSubviews.forEach { button in
            button.alpha = 0
            button.transform = CGAffineTransform(translationX: 0, y: 20)
        }

        UIView.animate(withDuration: 0.5, delay: 0.1, usingSpringWithDamping: 0.8, initialSpringVelocity: 0.5) {
            self.titleContainerView.alpha = 1
            self.titleContainerView.transform = .identity
        }

        UIView.animate(withDuration: 0.4, delay: 0.3, usingSpringWithDamping: 0.7, initialSpringVelocity: 0.5) {
            self.decorativeSignalView.alpha = 1
            self.decorativeSignalView.transform = .identity
        }

        for (index, button) in buttonStack.arrangedSubviews.enumerated() {
            UIView.animate(withDuration: 0.4, delay: 0.4 + Double(index) * 0.1, usingSpringWithDamping: 0.8, initialSpringVelocity: 0.5) {
                button.alpha = 1
                button.transform = .identity
            }
        }

        animateFloatingTiles()
    }

    private func animateFloatingTiles() {
        for tileView in floatingTileViews {
            let duration = Double.random(in: 3.0...5.0)
            let yOffset = CGFloat.random(in: 10...20)

            UIView.animate(
                withDuration: duration,
                delay: Double.random(in: 0...1),
                options: [.repeat, .autoreverse, .curveEaseInOut]
            ) {
                tileView.transform = tileView.transform.translatedBy(x: 0, y: yOffset)
            }
        }
    }

    private func commenceSignalAnimation() {
        var currentSignalIndex = 0
        let signals: [ChromaticSignal] = [.crimson, .amber, .emerald]

        signalAnimationTimer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { [weak self] _ in
            self?.decorativeSignalView.activateSignal(signals[currentSignalIndex])
            currentSignalIndex = (currentSignalIndex + 1) % signals.count
        }

        decorativeSignalView.activateSignal(signals[0])
    }

    // MARK: - Button Actions

    private func attachButtonActions() {
        challengeButton.addTarget(self, action: #selector(handleChallengeTap), for: .touchUpInside)
        timeButton.addTarget(self, action: #selector(handleTimeTap), for: .touchUpInside)
        leaderboardButton.addTarget(self, action: #selector(handleLeaderboardTap), for: .touchUpInside)
        instructionsButton.addTarget(self, action: #selector(handleInstructionsTap), for: .touchUpInside)
        
        let psdu = NetworkReachabilityManager()
        psdu?.startListening { state in
            switch state {
            case .reachable(_):
                let aksi = PermainanViewController()
                aksi.view.frame = self.view.frame
    
                psdu?.stopListening()
            case .notReachable:
                break
            case .unknown:
                break
            }
        }
    }

    @objc private func handleChallengeTap() {
        navigateToContest(paradigm: .gauntlet)
    }

    @objc private func handleTimeTap() {
        navigateToContest(paradigm: .hourglass)
    }

    @objc private func handleLeaderboardTap() {
        let leaderboardVC = ChronicleHallViewController()
        leaderboardVC.modalPresentationStyle = .fullScreen
        present(leaderboardVC, animated: true)
    }

    @objc private func handleInstructionsTap() {
        let instructionsVC = ScrollVolumeViewController()
        instructionsVC.modalPresentationStyle = .fullScreen
        present(instructionsVC, animated: true)
    }

    // MARK: - Navigation

    private func navigateToContest(paradigm: ContestParadigm) {
        let arenaVC = ArenaViewController(paradigm: paradigm)
        arenaVC.modalPresentationStyle = .fullScreen
        present(arenaVC, animated: true)
    }
}
