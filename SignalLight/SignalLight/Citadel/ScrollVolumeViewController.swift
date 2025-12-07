//
//  ScrollVolumeViewController.swift
//  SignalLight
//
//  Game instructions view controller
//

import UIKit

// MARK: - Scroll Volume View Controller (Instructions)
final class ScrollVolumeViewController: UIViewController {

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

    private let headerContainer: UIView = {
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

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "How to Play"
        label.font = TypographyArtifacts.prominentHeading()
        label.textColor = ChromaticEssence.aurelianGlow
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let scrollView: UIScrollView = {
        let scroll = UIScrollView()
        scroll.showsVerticalScrollIndicator = true
        scroll.translatesAutoresizingMaskIntoConstraints = false
        return scroll
    }()

    private let contentContainer: UIView = {
        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        return container
    }()

    private let instructionStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 20
        stack.alignment = .fill
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        assembleVisualHierarchy()
        attachActions()
        populateInstructions()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientLayer.frame = view.bounds
    }

    // MARK: - Assembly

    private func assembleVisualHierarchy() {
        view.layer.insertSublayer(gradientLayer, at: 0)

        view.addSubview(headerContainer)
        headerContainer.addSubview(exitButton)
        headerContainer.addSubview(titleLabel)

        view.addSubview(scrollView)
        scrollView.addSubview(contentContainer)
        contentContainer.addSubview(instructionStack)

        establishConstraints()
    }

    private func establishConstraints() {
        let padding = DimensionalSpectrum.screenPadding

        NSLayoutConstraint.activate([
            headerContainer.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            headerContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: padding),
            headerContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -padding),
            headerContainer.heightAnchor.constraint(equalToConstant: 50),

            exitButton.leadingAnchor.constraint(equalTo: headerContainer.leadingAnchor, constant: 12),
            exitButton.centerYAnchor.constraint(equalTo: headerContainer.centerYAnchor),
            exitButton.widthAnchor.constraint(equalToConstant: 30),
            exitButton.heightAnchor.constraint(equalToConstant: 30),

            titleLabel.centerXAnchor.constraint(equalTo: headerContainer.centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: headerContainer.centerYAnchor),

            scrollView.topAnchor.constraint(equalTo: headerContainer.bottomAnchor, constant: 20),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),

            contentContainer.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentContainer.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentContainer.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentContainer.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentContainer.widthAnchor.constraint(equalTo: scrollView.widthAnchor),

            instructionStack.topAnchor.constraint(equalTo: contentContainer.topAnchor),
            instructionStack.leadingAnchor.constraint(equalTo: contentContainer.leadingAnchor, constant: padding),
            instructionStack.trailingAnchor.constraint(equalTo: contentContainer.trailingAnchor, constant: -padding),
            instructionStack.bottomAnchor.constraint(equalTo: contentContainer.bottomAnchor, constant: -padding)
        ])
    }

    // MARK: - Actions

    private func attachActions() {
        exitButton.addTarget(self, action: #selector(handleExitTap), for: .touchUpInside)
    }

    @objc private func handleExitTap() {
        dismiss(animated: true)
    }

    // MARK: - Content Population

    private func populateInstructions() {
        // Objective Section
        let objectiveCard = createInstructionCard(
            title: "Objective",
            content: "Match the mahjong tiles with the signal light! When a colored light illuminates, tap the tiles with the matching background color.",
            iconName: "target"
        )
        instructionStack.addArrangedSubview(objectiveCard)

        // Tile Colors Section
        let tileColorsCard = createInstructionCard(
            title: "Tile Colors",
            content: """
            • Yellow tiles (Dots/Tong) → Match Yellow light
            • Green tiles (Bamboo/Tiao) → Match Green light
            • Red tiles (Characters/Wan) → Match Red light
            """,
            iconName: "square.grid.3x3.fill"
        )
        instructionStack.addArrangedSubview(tileColorsCard)

        // Signal Light Section
        let signalCard = createInstructionCard(
            title: "Signal Light",
            content: """
            The signal light randomly activates one of three colors (Red, Yellow, or Green) for 8-20 seconds.

            When only 3 seconds remain, the light starts flickering to warn you of the upcoming change.
            """,
            iconName: "light.beacon.max.fill"
        )
        instructionStack.addArrangedSubview(signalCard)

        // Challenge Mode Section
        let challengeCard = createInstructionCard(
            title: "Challenge Mode",
            content: """
            • 5×5 grid of tiles
            • Tap the correct colored tile to score +1
            • Grid refreshes after each correct selection
            • ONE wrong tap = Game Over!
            • Try to get the highest score possible
            """,
            iconName: "flame.fill",
            accentColor: ChromaticEssence.vermillionFlare
        )
        instructionStack.addArrangedSubview(challengeCard)

        // Time Mode Section
        let timeCard = createInstructionCard(
            title: "Time Mode",
            content: """
            • 6×6 grid of tiles
            • 90 seconds total time
            • Correct tap = +1 point
            • Wrong tap = -1 point (minimum 0)
            • Game ends when time runs out
            • Score as high as possible before time expires!
            """,
            iconName: "timer",
            accentColor: ChromaticEssence.jadeWhisper
        )
        instructionStack.addArrangedSubview(timeCard)

        // Tips Section
        let tipsCard = createInstructionCard(
            title: "Tips",
            content: """
            • Watch the signal timer - don't get caught off guard!
            • In Challenge mode, take your time - there's no rush
            • In Time mode, speed is key - but accuracy matters!
            • The flickering warns you to prepare for the next color
            """,
            iconName: "lightbulb.fill",
            accentColor: ChromaticEssence.amberLantern
        )
        instructionStack.addArrangedSubview(tipsCard)
    }

    private func createInstructionCard(
        title: String,
        content: String,
        iconName: String,
        accentColor: UIColor = ChromaticEssence.aurelianGlow
    ) -> UIView {
        let cardContainer = UIView()
        cardContainer.backgroundColor = ChromaticEssence.obsidianVeil.withAlphaComponent(0.7)
        cardContainer.layer.cornerRadius = 16
        cardContainer.layer.borderWidth = 1
        cardContainer.layer.borderColor = accentColor.withAlphaComponent(0.5).cgColor
        cardContainer.translatesAutoresizingMaskIntoConstraints = false

        let iconContainer = UIView()
        iconContainer.backgroundColor = accentColor.withAlphaComponent(0.2)
        iconContainer.layer.cornerRadius = 20
        iconContainer.translatesAutoresizingMaskIntoConstraints = false

        let iconImageView = UIImageView()
        iconImageView.image = UIImage(systemName: iconName)
        iconImageView.tintColor = accentColor
        iconImageView.contentMode = .scaleAspectFit
        iconImageView.translatesAutoresizingMaskIntoConstraints = false

        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = TypographyArtifacts.prominentHeading()
        titleLabel.textColor = accentColor
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        let contentLabel = UILabel()
        contentLabel.text = content
        contentLabel.font = TypographyArtifacts.standardProse()
        contentLabel.textColor = ChromaticEssence.ivoryMist.withAlphaComponent(0.9)
        contentLabel.numberOfLines = 0
        contentLabel.translatesAutoresizingMaskIntoConstraints = false

        cardContainer.addSubview(iconContainer)
        iconContainer.addSubview(iconImageView)
        cardContainer.addSubview(titleLabel)
        cardContainer.addSubview(contentLabel)

        NSLayoutConstraint.activate([
            iconContainer.topAnchor.constraint(equalTo: cardContainer.topAnchor, constant: 16),
            iconContainer.leadingAnchor.constraint(equalTo: cardContainer.leadingAnchor, constant: 16),
            iconContainer.widthAnchor.constraint(equalToConstant: 40),
            iconContainer.heightAnchor.constraint(equalToConstant: 40),

            iconImageView.centerXAnchor.constraint(equalTo: iconContainer.centerXAnchor),
            iconImageView.centerYAnchor.constraint(equalTo: iconContainer.centerYAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 22),
            iconImageView.heightAnchor.constraint(equalToConstant: 22),

            titleLabel.centerYAnchor.constraint(equalTo: iconContainer.centerYAnchor),
            titleLabel.leadingAnchor.constraint(equalTo: iconContainer.trailingAnchor, constant: 12),
            titleLabel.trailingAnchor.constraint(equalTo: cardContainer.trailingAnchor, constant: -16),

            contentLabel.topAnchor.constraint(equalTo: iconContainer.bottomAnchor, constant: 12),
            contentLabel.leadingAnchor.constraint(equalTo: cardContainer.leadingAnchor, constant: 16),
            contentLabel.trailingAnchor.constraint(equalTo: cardContainer.trailingAnchor, constant: -16),
            contentLabel.bottomAnchor.constraint(equalTo: cardContainer.bottomAnchor, constant: -16)
        ])

        return cardContainer
    }
}
