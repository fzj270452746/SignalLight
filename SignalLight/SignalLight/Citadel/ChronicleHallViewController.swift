//
//  ChronicleHallViewController.swift
//  SignalLight
//
//  Leaderboard view controller showing both mode rankings
//

import UIKit

// MARK: - Chronicle Hall View Controller (Leaderboard)
final class ChronicleHallViewController: UIViewController {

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
        label.text = "Leaderboard"
        label.font = TypographyArtifacts.prominentHeading()
        label.textColor = ChromaticEssence.aurelianGlow
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let segmentedControl: UISegmentedControl = {
        let control = UISegmentedControl(items: ["Challenge", "Time"])
        control.selectedSegmentIndex = 0
        control.backgroundColor = ChromaticEssence.obsidianVeil
        control.selectedSegmentTintColor = ChromaticEssence.aurelianGlow
        control.setTitleTextAttributes([.foregroundColor: ChromaticEssence.ivoryMist], for: .normal)
        control.setTitleTextAttributes([.foregroundColor: ChromaticEssence.ebonyInk], for: .selected)
        control.translatesAutoresizingMaskIntoConstraints = false
        return control
    }()

    private let tableContainerView: UIView = {
        let container = UIView()
        container.backgroundColor = ChromaticEssence.obsidianVeil.withAlphaComponent(0.6)
        container.layer.cornerRadius = 20
        container.layer.borderWidth = 2
        container.layer.borderColor = ChromaticEssence.aurelianGlow.cgColor
        container.translatesAutoresizingMaskIntoConstraints = false
        return container
    }()

    private lazy var tableView: UITableView = {
        let table = UITableView(frame: .zero, style: .plain)
        table.backgroundColor = .clear
        table.separatorStyle = .none
        table.delegate = self
        table.dataSource = self
        table.register(LaureateEntryCell.self, forCellReuseIdentifier: LaureateEntryCell.reuseIdentifier)
        table.translatesAutoresizingMaskIntoConstraints = false
        return table
    }()

    private let emptyStateLabel: UILabel = {
        let label = UILabel()
        label.text = "No records yet.\nStart playing to see your scores!"
        label.font = TypographyArtifacts.standardProse()
        label.textColor = ChromaticEssence.slateEcho
        label.textAlignment = .center
        label.numberOfLines = 0
        label.isHidden = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    // MARK: - Properties

    private var currentParadigm: ContestParadigm = .gauntlet
    private var displayedRecords: [LaureateRecord] = []
    private let annalsKeeper = AnnalsKeeper.sharedVault

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        assembleVisualHierarchy()
        attachActions()
        refreshRecords()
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

        view.addSubview(segmentedControl)
        view.addSubview(tableContainerView)
        tableContainerView.addSubview(tableView)
        tableContainerView.addSubview(emptyStateLabel)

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

            segmentedControl.topAnchor.constraint(equalTo: headerContainer.bottomAnchor, constant: 20),
            segmentedControl.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: padding),
            segmentedControl.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -padding),
            segmentedControl.heightAnchor.constraint(equalToConstant: 40),

            tableContainerView.topAnchor.constraint(equalTo: segmentedControl.bottomAnchor, constant: 20),
            tableContainerView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: padding),
            tableContainerView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -padding),
            tableContainerView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -padding),

            tableView.topAnchor.constraint(equalTo: tableContainerView.topAnchor, constant: 12),
            tableView.leadingAnchor.constraint(equalTo: tableContainerView.leadingAnchor, constant: 12),
            tableView.trailingAnchor.constraint(equalTo: tableContainerView.trailingAnchor, constant: -12),
            tableView.bottomAnchor.constraint(equalTo: tableContainerView.bottomAnchor, constant: -12),

            emptyStateLabel.centerXAnchor.constraint(equalTo: tableContainerView.centerXAnchor),
            emptyStateLabel.centerYAnchor.constraint(equalTo: tableContainerView.centerYAnchor)
        ])
    }

    // MARK: - Actions

    private func attachActions() {
        exitButton.addTarget(self, action: #selector(handleExitTap), for: .touchUpInside)
        segmentedControl.addTarget(self, action: #selector(handleSegmentChange), for: .valueChanged)
    }

    @objc private func handleExitTap() {
        dismiss(animated: true)
    }

    @objc private func handleSegmentChange() {
        currentParadigm = segmentedControl.selectedSegmentIndex == 0 ? .gauntlet : .hourglass
        refreshRecords()
    }

    // MARK: - Data Management

    private func refreshRecords() {
        displayedRecords = annalsKeeper.retrieveApexRecords(forParadigm: currentParadigm, limit: 50)
        tableView.reloadData()
        emptyStateLabel.isHidden = !displayedRecords.isEmpty
    }
}

// MARK: - UITableViewDataSource
extension ChronicleHallViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return displayedRecords.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: LaureateEntryCell.reuseIdentifier, for: indexPath) as! LaureateEntryCell
        let record = displayedRecords[indexPath.row]
        cell.configure(rank: indexPath.row + 1, record: record)
        return cell
    }
}

// MARK: - UITableViewDelegate
extension ChronicleHallViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return indexPath.row < 3 ? 80 : 60
    }
}

// MARK: - Laureate Entry Cell
final class LaureateEntryCell: UITableViewCell {

    static let reuseIdentifier = "LaureateEntryCell"

    // MARK: - Visual Components

    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = ChromaticEssence.ivoryMist.withAlphaComponent(0.1)
        view.layer.cornerRadius = 12
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let rankBadge: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 18
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let rankLabel: UILabel = {
        let label = UILabel()
        label.font = TypographyArtifacts.prominentHeading()
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let nameLabel: UILabel = {
        let label = UILabel()
        label.font = TypographyArtifacts.standardProse()
        label.textColor = ChromaticEssence.ivoryMist
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let scoreLabel: UILabel = {
        let label = UILabel()
        label.font = TypographyArtifacts.prominentHeading()
        label.textColor = ChromaticEssence.aurelianGlow
        label.textAlignment = .right
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let dateLabel: UILabel = {
        let label = UILabel()
        label.font = TypographyArtifacts.delicateCaption()
        label.textColor = ChromaticEssence.slateEcho
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    // MARK: - Initialization

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        assembleVisualHierarchy()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Assembly

    private func assembleVisualHierarchy() {
        backgroundColor = .clear
        selectionStyle = .none

        contentView.addSubview(containerView)
        containerView.addSubview(rankBadge)
        rankBadge.addSubview(rankLabel)
        containerView.addSubview(nameLabel)
        containerView.addSubview(scoreLabel)
        containerView.addSubview(dateLabel)

        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 4),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -4),

            rankBadge.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 12),
            rankBadge.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            rankBadge.widthAnchor.constraint(equalToConstant: 36),
            rankBadge.heightAnchor.constraint(equalToConstant: 36),

            rankLabel.centerXAnchor.constraint(equalTo: rankBadge.centerXAnchor),
            rankLabel.centerYAnchor.constraint(equalTo: rankBadge.centerYAnchor),

            nameLabel.leadingAnchor.constraint(equalTo: rankBadge.trailingAnchor, constant: 12),
            nameLabel.centerYAnchor.constraint(equalTo: containerView.centerYAnchor, constant: -8),

            dateLabel.leadingAnchor.constraint(equalTo: rankBadge.trailingAnchor, constant: 12),
            dateLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 2),

            scoreLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            scoreLabel.centerYAnchor.constraint(equalTo: containerView.centerYAnchor)
        ])
    }

    // MARK: - Configuration

    func configure(rank: Int, record: LaureateRecord) {
        rankLabel.text = "\(rank)"
        nameLabel.text = record.cognomen
        scoreLabel.text = "\(record.tally)"

        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .short
        dateFormatter.timeStyle = .short
        dateLabel.text = dateFormatter.string(from: record.epochTimestamp)

        configureRankAppearance(rank: rank)
    }

    private func configureRankAppearance(rank: Int) {
        switch rank {
        case 1:
            rankBadge.backgroundColor = ChromaticEssence.goldMedallion
            rankLabel.textColor = ChromaticEssence.ebonyInk
            containerView.backgroundColor = ChromaticEssence.goldMedallion.withAlphaComponent(0.2)
            containerView.layer.borderWidth = 2
            containerView.layer.borderColor = ChromaticEssence.goldMedallion.cgColor
        case 2:
            rankBadge.backgroundColor = ChromaticEssence.silverCrest
            rankLabel.textColor = ChromaticEssence.ebonyInk
            containerView.backgroundColor = ChromaticEssence.silverCrest.withAlphaComponent(0.15)
            containerView.layer.borderWidth = 1
            containerView.layer.borderColor = ChromaticEssence.silverCrest.cgColor
        case 3:
            rankBadge.backgroundColor = ChromaticEssence.bronzeEmblem
            rankLabel.textColor = .white
            containerView.backgroundColor = ChromaticEssence.bronzeEmblem.withAlphaComponent(0.15)
            containerView.layer.borderWidth = 1
            containerView.layer.borderColor = ChromaticEssence.bronzeEmblem.cgColor
        default:
            rankBadge.backgroundColor = ChromaticEssence.slateEcho
            rankLabel.textColor = .white
            containerView.backgroundColor = ChromaticEssence.ivoryMist.withAlphaComponent(0.05)
            containerView.layer.borderWidth = 0
        }
    }
}
