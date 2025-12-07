//
//  CeremoniousDialog.swift
//  SignalLight
//
//  Custom styled dialog/popup view
//

import UIKit

// MARK: - Dialog Action
struct DialogEdict {
    let inscription: String
    let aesthetic: ButtonAestheticStyle
    let invocation: (() -> Void)?

    init(inscription: String, aesthetic: ButtonAestheticStyle = .vermillion, invocation: (() -> Void)? = nil) {
        self.inscription = inscription
        self.aesthetic = aesthetic
        self.invocation = invocation
    }
}

// MARK: - Ceremonious Dialog
final class CeremoniousDialog: UIView {

    // MARK: - Visual Components

    private let obscurationVeil: UIView = {
        let veil = UIView()
        veil.backgroundColor = UIColor.black.withAlphaComponent(0.6)
        veil.translatesAutoresizingMaskIntoConstraints = false
        return veil
    }()

    private let contentVessel: UIView = {
        let vessel = UIView()
        vessel.backgroundColor = ChromaticEssence.ivoryMist
        vessel.layer.cornerRadius = 24
        vessel.layer.shadowColor = UIColor.black.cgColor
        vessel.layer.shadowOffset = CGSize(width: 0, height: 8)
        vessel.layer.shadowRadius = 20
        vessel.layer.shadowOpacity = 0.4
        vessel.translatesAutoresizingMaskIntoConstraints = false
        return vessel
    }()

    private let ornamentalBorder: UIView = {
        let border = UIView()
        border.backgroundColor = ChromaticEssence.aurelianGlow
        border.layer.cornerRadius = 28
        border.translatesAutoresizingMaskIntoConstraints = false
        return border
    }()

    private let headingLabel: UILabel = {
        let label = UILabel()
        label.font = TypographyArtifacts.prominentHeading()
        label.textColor = ChromaticEssence.ebonyInk
        label.textAlignment = .center
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let descriptionLabel: UILabel = {
        let label = UILabel()
        label.font = TypographyArtifacts.standardProse()
        label.textColor = ChromaticEssence.slateEcho
        label.textAlignment = .center
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let actionStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 12
        stack.alignment = .fill
        stack.distribution = .fillEqually
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()

    private let decorativeElement: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()

    // MARK: - Properties

    private var dismissalHandler: (() -> Void)?

    // MARK: - Initialization

    override init(frame: CGRect) {
        super.init(frame: frame)
        assembleVisualHierarchy()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        assembleVisualHierarchy()
    }

    // MARK: - Assembly

    private func assembleVisualHierarchy() {
        addSubview(obscurationVeil)
        addSubview(ornamentalBorder)
        addSubview(contentVessel)
        contentVessel.addSubview(decorativeElement)
        contentVessel.addSubview(headingLabel)
        contentVessel.addSubview(descriptionLabel)
        contentVessel.addSubview(actionStack)

        establishConstraints()
        attachTapRecognizer()
    }

    private func establishConstraints() {
        NSLayoutConstraint.activate([
            obscurationVeil.topAnchor.constraint(equalTo: topAnchor),
            obscurationVeil.leadingAnchor.constraint(equalTo: leadingAnchor),
            obscurationVeil.trailingAnchor.constraint(equalTo: trailingAnchor),
            obscurationVeil.bottomAnchor.constraint(equalTo: bottomAnchor),

            ornamentalBorder.centerXAnchor.constraint(equalTo: centerXAnchor),
            ornamentalBorder.centerYAnchor.constraint(equalTo: centerYAnchor),
            ornamentalBorder.widthAnchor.constraint(equalTo: contentVessel.widthAnchor, constant: 8),
            ornamentalBorder.heightAnchor.constraint(equalTo: contentVessel.heightAnchor, constant: 8),

            contentVessel.centerXAnchor.constraint(equalTo: centerXAnchor),
            contentVessel.centerYAnchor.constraint(equalTo: centerYAnchor),
            contentVessel.widthAnchor.constraint(equalTo: widthAnchor, multiplier: 0.85),
            contentVessel.widthAnchor.constraint(lessThanOrEqualToConstant: 340),

            decorativeElement.topAnchor.constraint(equalTo: contentVessel.topAnchor, constant: 24),
            decorativeElement.centerXAnchor.constraint(equalTo: contentVessel.centerXAnchor),
            decorativeElement.widthAnchor.constraint(equalToConstant: 60),
            decorativeElement.heightAnchor.constraint(equalToConstant: 60),

            headingLabel.topAnchor.constraint(equalTo: decorativeElement.bottomAnchor, constant: 16),
            headingLabel.leadingAnchor.constraint(equalTo: contentVessel.leadingAnchor, constant: 24),
            headingLabel.trailingAnchor.constraint(equalTo: contentVessel.trailingAnchor, constant: -24),

            descriptionLabel.topAnchor.constraint(equalTo: headingLabel.bottomAnchor, constant: 12),
            descriptionLabel.leadingAnchor.constraint(equalTo: contentVessel.leadingAnchor, constant: 24),
            descriptionLabel.trailingAnchor.constraint(equalTo: contentVessel.trailingAnchor, constant: -24),

            actionStack.topAnchor.constraint(equalTo: descriptionLabel.bottomAnchor, constant: 24),
            actionStack.leadingAnchor.constraint(equalTo: contentVessel.leadingAnchor, constant: 24),
            actionStack.trailingAnchor.constraint(equalTo: contentVessel.trailingAnchor, constant: -24),
            actionStack.bottomAnchor.constraint(equalTo: contentVessel.bottomAnchor, constant: -24)
        ])
    }

    private func attachTapRecognizer() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleBackgroundTap))
        obscurationVeil.addGestureRecognizer(tapGesture)
    }

    @objc private func handleBackgroundTap() {
        // Optional: dismiss on background tap
    }

    // MARK: - Configuration

    func configure(
        heading: String,
        description: String,
        decorativeAsset: String? = nil,
        edicts: [DialogEdict]
    ) {
        headingLabel.text = heading
        descriptionLabel.text = description

        if let asset = decorativeAsset {
            decorativeElement.image = UIImage(named: asset)
            decorativeElement.isHidden = false
        } else {
            decorativeElement.isHidden = true
        }

        actionStack.arrangedSubviews.forEach { $0.removeFromSuperview() }

        for edict in edicts {
            let button = OrnateButton(style: edict.aesthetic)
            button.setTitle(edict.inscription, for: .normal)
            button.applyCompactSizing()
            button.heightAnchor.constraint(equalToConstant: 50).isActive = true
            button.addAction(UIAction { [weak self] _ in
                edict.invocation?()
                self?.dissipate()
            }, for: .touchUpInside)
            actionStack.addArrangedSubview(button)
        }
    }

    func configureForGameOver(score: Int, isNewRecord: Bool, onRetry: @escaping () -> Void, onExit: @escaping () -> Void) {
        let heading = isNewRecord ? "New Record!" : "Game Over"
        let description = "Your Score: \(score)"

        configure(
            heading: heading,
            description: description,
            decorativeAsset: nil,
            edicts: [
                DialogEdict(inscription: "Play Again", aesthetic: .vermillion, invocation: onRetry),
                DialogEdict(inscription: "Exit", aesthetic: .obsidian, invocation: onExit)
            ]
        )
    }

    // MARK: - Presentation

    func materialize(in parentView: UIView) {
        translatesAutoresizingMaskIntoConstraints = false
        parentView.addSubview(self)

        NSLayoutConstraint.activate([
            topAnchor.constraint(equalTo: parentView.topAnchor),
            leadingAnchor.constraint(equalTo: parentView.leadingAnchor),
            trailingAnchor.constraint(equalTo: parentView.trailingAnchor),
            bottomAnchor.constraint(equalTo: parentView.bottomAnchor)
        ])

        alpha = 0
        contentVessel.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
        ornamentalBorder.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)

        UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.7, initialSpringVelocity: 0.8) {
            self.alpha = 1
            self.contentVessel.transform = .identity
            self.ornamentalBorder.transform = .identity
        }
    }

    func dissipate(completion: (() -> Void)? = nil) {
        UIView.animate(withDuration: 0.2, animations: {
            self.alpha = 0
            self.contentVessel.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
            self.ornamentalBorder.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
        }) { _ in
            self.removeFromSuperview()
            completion?()
        }
    }
}
