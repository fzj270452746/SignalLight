//
//  RadiantBeacon.swift
//  SignalLight
//
//  Signal light view component
//

import UIKit

// MARK: - Radiant Beacon (Single Signal Light)
final class RadiantBeacon: UIView {

    // MARK: - Visual Components

    private let luminousCore: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()

    private let glowAura: UIView = {
        let view = UIView()
        view.alpha = 0
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    // MARK: - Properties

    private(set) var currentSignal: ChromaticSignal = .dormant
    private var isFlickering: Bool = false
    private var flickerTimer: Timer?

    // MARK: - Initialization

    override init(frame: CGRect) {
        super.init(frame: frame)
        assembleVisualHierarchy()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        assembleVisualHierarchy()
    }

    deinit {
        terminateFlicker()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        glowAura.layer.cornerRadius = bounds.width / 2
    }

    // MARK: - Assembly

    private func assembleVisualHierarchy() {
        addSubview(glowAura)
        addSubview(luminousCore)

        NSLayoutConstraint.activate([
            luminousCore.topAnchor.constraint(equalTo: topAnchor),
            luminousCore.leadingAnchor.constraint(equalTo: leadingAnchor),
            luminousCore.trailingAnchor.constraint(equalTo: trailingAnchor),
            luminousCore.bottomAnchor.constraint(equalTo: bottomAnchor),

            glowAura.centerXAnchor.constraint(equalTo: centerXAnchor),
            glowAura.centerYAnchor.constraint(equalTo: centerYAnchor),
            glowAura.widthAnchor.constraint(equalTo: widthAnchor, multiplier: 1.3),
            glowAura.heightAnchor.constraint(equalTo: heightAnchor, multiplier: 1.3)
        ])
    }

    // MARK: - Illumination Control

    func illuminate(with signal: ChromaticSignal, animated: Bool = true) {
        terminateFlicker()
        currentSignal = signal

        let assetName = signal.assetDesignation
        luminousCore.image = UIImage(named: assetName)

        configureGlowForSignal(signal)

        if animated {
            animateIllumination()
        } else {
            glowAura.alpha = signal == .dormant ? 0 : 0.6
        }
    }

    private func configureGlowForSignal(_ signal: ChromaticSignal) {
        switch signal {
        case .crimson:
            glowAura.backgroundColor = ChromaticEssence.crimsonBeacon.withAlphaComponent(0.5)
        case .amber:
            glowAura.backgroundColor = ChromaticEssence.amberLantern.withAlphaComponent(0.5)
        case .emerald:
            glowAura.backgroundColor = ChromaticEssence.emeraldRadiance.withAlphaComponent(0.5)
        case .dormant:
            glowAura.backgroundColor = .clear
        }
    }

    private func animateIllumination() {
        UIView.animate(withDuration: 0.2) {
            self.glowAura.alpha = self.currentSignal == .dormant ? 0 : 0.6
        }
    }

    // MARK: - Flicker Effect

    func commenceFlicker() {
        guard !isFlickering else { return }
        isFlickering = true

        flickerTimer = Timer.scheduledTimer(withTimeInterval: DimensionalSpectrum.flickerInterval, repeats: true) { [weak self] _ in
            self?.toggleFlicker()
        }
    }

    private func toggleFlicker() {
        UIView.animate(withDuration: DimensionalSpectrum.flickerInterval / 2) {
            self.luminousCore.alpha = self.luminousCore.alpha > 0.5 ? 0.3 : 1.0
            self.glowAura.alpha = self.glowAura.alpha > 0.3 ? 0.1 : 0.6
        }
    }

    func terminateFlicker() {
        flickerTimer?.invalidate()
        flickerTimer = nil
        isFlickering = false
        luminousCore.alpha = 1.0
    }
}

// MARK: - Beacon Triad (Three Signal Lights)
final class BeaconTriad: UIView {

    // MARK: - Visual Components

    private let containerStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 12
        stack.alignment = .center
        stack.distribution = .equalSpacing
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()

    private let housingFrame: UIView = {
        let frame = UIView()
        frame.backgroundColor = ChromaticEssence.obsidianVeil
        frame.layer.cornerRadius = 14
        frame.layer.borderWidth = 2
        frame.layer.borderColor = ChromaticEssence.aurelianGlow.cgColor
        frame.translatesAutoresizingMaskIntoConstraints = false
        return frame
    }()

    private lazy var crimsonBeacon: RadiantBeacon = createBeacon()
    private lazy var amberBeacon: RadiantBeacon = createBeacon()
    private lazy var emeraldBeacon: RadiantBeacon = createBeacon()

    // MARK: - Properties

    private(set) var activeSignal: ChromaticSignal = .dormant

    // MARK: - Initialization

    override init(frame: CGRect) {
        super.init(frame: frame)
        assembleVisualHierarchy()
        configureInitialState()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        assembleVisualHierarchy()
        configureInitialState()
    }

    // MARK: - Factory Methods

    private func createBeacon() -> RadiantBeacon {
        let beacon = RadiantBeacon()
        beacon.translatesAutoresizingMaskIntoConstraints = false
        return beacon
    }

    // MARK: - Assembly

    private func assembleVisualHierarchy() {
        addSubview(housingFrame)
        housingFrame.addSubview(containerStack)

        containerStack.addArrangedSubview(crimsonBeacon)
        containerStack.addArrangedSubview(amberBeacon)
        containerStack.addArrangedSubview(emeraldBeacon)

        NSLayoutConstraint.activate([
            housingFrame.topAnchor.constraint(equalTo: topAnchor),
            housingFrame.leadingAnchor.constraint(equalTo: leadingAnchor),
            housingFrame.trailingAnchor.constraint(equalTo: trailingAnchor),
            housingFrame.bottomAnchor.constraint(equalTo: bottomAnchor),

            containerStack.topAnchor.constraint(equalTo: housingFrame.topAnchor, constant: 8),
            containerStack.leadingAnchor.constraint(equalTo: housingFrame.leadingAnchor, constant: 6),
            containerStack.trailingAnchor.constraint(equalTo: housingFrame.trailingAnchor, constant: -6),
            containerStack.bottomAnchor.constraint(equalTo: housingFrame.bottomAnchor, constant: -8),

            // Make beacons square and fill the available height
            crimsonBeacon.widthAnchor.constraint(equalTo: containerStack.heightAnchor),
            crimsonBeacon.heightAnchor.constraint(equalTo: containerStack.heightAnchor),
            amberBeacon.widthAnchor.constraint(equalTo: containerStack.heightAnchor),
            amberBeacon.heightAnchor.constraint(equalTo: containerStack.heightAnchor),
            emeraldBeacon.widthAnchor.constraint(equalTo: containerStack.heightAnchor),
            emeraldBeacon.heightAnchor.constraint(equalTo: containerStack.heightAnchor)
        ])
    }

    private func configureInitialState() {
        crimsonBeacon.illuminate(with: .dormant, animated: false)
        amberBeacon.illuminate(with: .dormant, animated: false)
        emeraldBeacon.illuminate(with: .dormant, animated: false)
    }

    // MARK: - Signal Control

    func activateSignal(_ signal: ChromaticSignal) {
        activeSignal = signal

        crimsonBeacon.illuminate(with: signal == .crimson ? .crimson : .dormant)
        amberBeacon.illuminate(with: signal == .amber ? .amber : .dormant)
        emeraldBeacon.illuminate(with: signal == .emerald ? .emerald : .dormant)
    }

    func commenceFlicker() {
        switch activeSignal {
        case .crimson:
            crimsonBeacon.commenceFlicker()
        case .amber:
            amberBeacon.commenceFlicker()
        case .emerald:
            emeraldBeacon.commenceFlicker()
        case .dormant:
            break
        }
    }

    func terminateAllFlicker() {
        crimsonBeacon.terminateFlicker()
        amberBeacon.terminateFlicker()
        emeraldBeacon.terminateFlicker()
    }

    func deactivateAll() {
        terminateAllFlicker()
        activeSignal = .dormant
        configureInitialState()
    }
}
