//
//  PorcelainFragment.swift
//  SignalLight
//
//  Mahjong tile cell view component
//

import UIKit

// MARK: - Porcelain Fragment Delegate
protocol PorcelainFragmentDelegate: AnyObject {
    func fragmentWasTouched(_ fragment: PorcelainFragment)
}

// MARK: - Porcelain Fragment (Mahjong Tile Cell)
final class PorcelainFragment: UIView {

    // MARK: - Visual Components

    private let tileImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.layer.cornerRadius = DimensionalSpectrum.tileCornerArc
        imageView.clipsToBounds = true
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()

    private let selectionOverlay: UIView = {
        let overlay = UIView()
        overlay.backgroundColor = UIColor.white.withAlphaComponent(0.3)
        overlay.layer.cornerRadius = DimensionalSpectrum.tileCornerArc
        overlay.alpha = 0
        overlay.isUserInteractionEnabled = false
        overlay.translatesAutoresizingMaskIntoConstraints = false
        return overlay
    }()

    private let shadowContainer: UIView = {
        let container = UIView()
        container.backgroundColor = .clear
        container.layer.shadowColor = UIColor.black.cgColor
        container.layer.shadowOffset = CGSize(width: 0, height: 3)
        container.layer.shadowRadius = DimensionalSpectrum.tileShadowBlur
        container.layer.shadowOpacity = 0.35
        container.translatesAutoresizingMaskIntoConstraints = false
        return container
    }()

    // MARK: - Properties

    private(set) var boundTile: PorcelainTile?
    private(set) var gridPosition: (row: Int, column: Int) = (0, 0)
    weak var delegate: PorcelainFragmentDelegate?
    private var isInteractionEnabled: Bool = true

    // MARK: - Initialization

    override init(frame: CGRect) {
        super.init(frame: frame)
        assembleVisualHierarchy()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        assembleVisualHierarchy()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        shadowContainer.layer.shadowPath = UIBezierPath(
            roundedRect: shadowContainer.bounds,
            cornerRadius: DimensionalSpectrum.tileCornerArc
        ).cgPath
    }

    // MARK: - Assembly

    private func assembleVisualHierarchy() {
        addSubview(shadowContainer)
        shadowContainer.addSubview(tileImageView)
        addSubview(selectionOverlay)

        NSLayoutConstraint.activate([
            shadowContainer.topAnchor.constraint(equalTo: topAnchor, constant: DimensionalSpectrum.tilePadding),
            shadowContainer.leadingAnchor.constraint(equalTo: leadingAnchor, constant: DimensionalSpectrum.tilePadding),
            shadowContainer.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -DimensionalSpectrum.tilePadding),
            shadowContainer.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -DimensionalSpectrum.tilePadding),

            tileImageView.topAnchor.constraint(equalTo: shadowContainer.topAnchor),
            tileImageView.leadingAnchor.constraint(equalTo: shadowContainer.leadingAnchor),
            tileImageView.trailingAnchor.constraint(equalTo: shadowContainer.trailingAnchor),
            tileImageView.bottomAnchor.constraint(equalTo: shadowContainer.bottomAnchor),

            selectionOverlay.topAnchor.constraint(equalTo: shadowContainer.topAnchor),
            selectionOverlay.leadingAnchor.constraint(equalTo: shadowContainer.leadingAnchor),
            selectionOverlay.trailingAnchor.constraint(equalTo: shadowContainer.trailingAnchor),
            selectionOverlay.bottomAnchor.constraint(equalTo: shadowContainer.bottomAnchor)
        ])

        attachTapRecognizer()
    }

    private func attachTapRecognizer() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleTileTouch))
        addGestureRecognizer(tapGesture)
        isUserInteractionEnabled = true
    }

    // MARK: - Configuration

    func bindTile(_ tile: PorcelainTile, atPosition position: (row: Int, column: Int)) {
        boundTile = tile
        gridPosition = position
        tileImageView.image = UIImage(named: tile.assetDesignation)
    }

    func setInteractionEnabled(_ enabled: Bool) {
        isInteractionEnabled = enabled
        alpha = enabled ? 1.0 : 0.7
    }

    // MARK: - Interaction Handling

    @objc private func handleTileTouch() {
        guard isInteractionEnabled else { return }
        animateTouchFeedback()
        delegate?.fragmentWasTouched(self)
    }

    private func animateTouchFeedback() {
        UIView.animate(withDuration: 0.1, animations: {
            self.selectionOverlay.alpha = 1.0
            self.transform = CGAffineTransform(scaleX: 0.92, y: 0.92)
        }) { _ in
            UIView.animate(withDuration: 0.15) {
                self.selectionOverlay.alpha = 0
                self.transform = .identity
            }
        }
    }

    // MARK: - Visual Feedback

    func animateCorrectSelection() {
        selectionOverlay.backgroundColor = ChromaticEssence.triumphantGlow.withAlphaComponent(0.5)

        UIView.animate(withDuration: 0.15, animations: {
            self.selectionOverlay.alpha = 1.0
            self.transform = CGAffineTransform(scaleX: 1.1, y: 1.1)
        }) { _ in
            UIView.animate(withDuration: 0.2) {
                self.selectionOverlay.alpha = 0
                self.transform = .identity
                self.selectionOverlay.backgroundColor = UIColor.white.withAlphaComponent(0.3)
            }
        }
    }

    func animateIncorrectSelection() {
        selectionOverlay.backgroundColor = ChromaticEssence.perilousRose.withAlphaComponent(0.5)

        let shakeAnimation = CAKeyframeAnimation(keyPath: "transform.translation.x")
        shakeAnimation.timingFunction = CAMediaTimingFunction(name: .linear)
        shakeAnimation.duration = 0.4
        shakeAnimation.values = [-10, 10, -8, 8, -5, 5, 0]

        layer.add(shakeAnimation, forKey: "shake")

        UIView.animate(withDuration: 0.2, animations: {
            self.selectionOverlay.alpha = 1.0
        }) { _ in
            UIView.animate(withDuration: 0.2) {
                self.selectionOverlay.alpha = 0
                self.selectionOverlay.backgroundColor = UIColor.white.withAlphaComponent(0.3)
            }
        }
    }

    func animateRefresh(completion: (() -> Void)? = nil) {
        UIView.animate(withDuration: DimensionalSpectrum.tileFlipDuration / 2, animations: {
            self.transform = CGAffineTransform(scaleX: 0.01, y: 1.0)
        }) { _ in
            UIView.animate(withDuration: DimensionalSpectrum.tileFlipDuration / 2, animations: {
                self.transform = .identity
            }) { _ in
                completion?()
            }
        }
    }
}
