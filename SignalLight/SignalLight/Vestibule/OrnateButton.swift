//
//  OrnateButton.swift
//  SignalLight
//
//  Custom styled button with mahjong theme
//

import UIKit

// MARK: - Button Aesthetic Style
enum ButtonAestheticStyle {
    case vermillion   // Red/Primary
    case jade         // Green/Secondary
    case amber        // Gold/Accent
    case obsidian     // Dark/Neutral

    var fillChroma: UIColor {
        switch self {
        case .vermillion: return ChromaticEssence.vermillionFlare
        case .jade: return ChromaticEssence.jadeWhisper
        case .amber: return ChromaticEssence.aurelianGlow
        case .obsidian: return ChromaticEssence.obsidianVeil
        }
    }

    var textChroma: UIColor {
        switch self {
        case .obsidian: return ChromaticEssence.ivoryMist
        default: return .white
        }
    }

    var borderChroma: UIColor {
        switch self {
        case .obsidian: return ChromaticEssence.aurelianGlow
        default: return .clear
        }
    }
}

// MARK: - Ornate Button
final class OrnateButton: UIButton {

    private var aestheticStyle: ButtonAestheticStyle = .vermillion
    private var elevationLayer: CALayer?
    private var shimmerLayer: CAGradientLayer?

    // MARK: - Initialization

    init(style: ButtonAestheticStyle = .vermillion) {
        super.init(frame: .zero)
        self.aestheticStyle = style
        assembleVisualHierarchy()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        assembleVisualHierarchy()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        recalibrateElevation()
        recalibrateShimmer()
    }

    // MARK: - Assembly

    private func assembleVisualHierarchy() {
        configureBaseAppearance()
        constructElevation()
        constructShimmer()
        attachInteractionHandlers()
    }

    private func configureBaseAppearance() {
        backgroundColor = aestheticStyle.fillChroma
        setTitleColor(aestheticStyle.textChroma, for: .normal)
        titleLabel?.font = TypographyArtifacts.prominentHeading()

        layer.cornerRadius = DimensionalSpectrum.buttonCornerArc
        layer.masksToBounds = false

        if aestheticStyle == .obsidian {
            layer.borderWidth = 2
            layer.borderColor = aestheticStyle.borderChroma.cgColor
        }

        if #available(iOS 15.0, *) {
            var configuration = UIButton.Configuration.plain()
            configuration.contentInsets = NSDirectionalEdgeInsets(
                top: DimensionalSpectrum.buttonVerticalPadding,
                leading: DimensionalSpectrum.buttonHorizontalPadding,
                bottom: DimensionalSpectrum.buttonVerticalPadding,
                trailing: DimensionalSpectrum.buttonHorizontalPadding
            )
            self.configuration = configuration
            self.configuration?.background.backgroundColor = aestheticStyle.fillChroma
        } else {
            contentEdgeInsets = UIEdgeInsets(
                top: DimensionalSpectrum.buttonVerticalPadding,
                left: DimensionalSpectrum.buttonHorizontalPadding,
                bottom: DimensionalSpectrum.buttonVerticalPadding,
                right: DimensionalSpectrum.buttonHorizontalPadding
            )
        }
    }

    private func constructElevation() {
        elevationLayer = CALayer()
        elevationLayer?.backgroundColor = UIColor.black.withAlphaComponent(0.3).cgColor
        elevationLayer?.cornerRadius = DimensionalSpectrum.buttonCornerArc

        if let elevation = elevationLayer {
            layer.insertSublayer(elevation, at: 0)
        }
    }

    private func constructShimmer() {
        shimmerLayer = CAGradientLayer()
        shimmerLayer?.colors = [
            UIColor.white.withAlphaComponent(0.0).cgColor,
            UIColor.white.withAlphaComponent(0.15).cgColor,
            UIColor.white.withAlphaComponent(0.0).cgColor
        ]
        shimmerLayer?.locations = [0.0, 0.5, 1.0]
        shimmerLayer?.startPoint = CGPoint(x: 0, y: 0)
        shimmerLayer?.endPoint = CGPoint(x: 0, y: 1)
        shimmerLayer?.cornerRadius = DimensionalSpectrum.buttonCornerArc

        if let shimmer = shimmerLayer {
            layer.addSublayer(shimmer)
        }
    }

    private func recalibrateElevation() {
        elevationLayer?.frame = CGRect(
            x: 0,
            y: DimensionalSpectrum.buttonElevation,
            width: bounds.width,
            height: bounds.height
        )
    }

    private func recalibrateShimmer() {
        shimmerLayer?.frame = CGRect(
            x: 0,
            y: 0,
            width: bounds.width,
            height: bounds.height * 0.5
        )
    }

    // MARK: - Interaction Handlers

    private func attachInteractionHandlers() {
        addTarget(self, action: #selector(handleTouchDown), for: .touchDown)
        addTarget(self, action: #selector(handleTouchUp), for: [.touchUpInside, .touchUpOutside, .touchCancel])
    }

    @objc private func handleTouchDown() {
        UIView.animate(withDuration: 0.1) {
            self.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
            self.alpha = 0.9
        }
    }

    @objc private func handleTouchUp() {
        UIView.animate(withDuration: 0.15, delay: 0, usingSpringWithDamping: 0.6, initialSpringVelocity: 0.8) {
            self.transform = .identity
            self.alpha = 1.0
        }
    }

    // MARK: - Public Configuration

    func reconfigureStyle(_ style: ButtonAestheticStyle) {
        aestheticStyle = style
        configureBaseAppearance()
    }

    func applyCompactSizing() {
        if #available(iOS 15.0, *) {
            var configuration = self.configuration ?? UIButton.Configuration.plain()
            configuration.contentInsets = NSDirectionalEdgeInsets(
                top: DimensionalSpectrum.buttonVerticalPadding * 0.6,
                leading: DimensionalSpectrum.buttonHorizontalPadding * 0.6,
                bottom: DimensionalSpectrum.buttonVerticalPadding * 0.6,
                trailing: DimensionalSpectrum.buttonHorizontalPadding * 0.6
            )
            self.configuration = configuration
        } else {
            contentEdgeInsets = UIEdgeInsets(
                top: DimensionalSpectrum.buttonVerticalPadding * 0.6,
                left: DimensionalSpectrum.buttonHorizontalPadding * 0.6,
                bottom: DimensionalSpectrum.buttonVerticalPadding * 0.6,
                right: DimensionalSpectrum.buttonHorizontalPadding * 0.6
            )
        }
        titleLabel?.font = TypographyArtifacts.standardProse()
    }
}
