//
//  TileTableau.swift
//  SignalLight
//
//  Mahjong grid view component
//

import UIKit

// MARK: - Tile Tableau Delegate
protocol TileTableauDelegate: AnyObject {
    func tableauDidSelectTile(_ tile: PorcelainTile, atPosition position: (row: Int, column: Int))
}

// MARK: - Tile Tableau (Mahjong Grid)
final class TileTableau: UIView {

    // MARK: - Visual Components

    private let gridContainer: UIView = {
        let container = UIView()
        container.backgroundColor = ChromaticEssence.obsidianVeil.withAlphaComponent(0.6)
        container.layer.cornerRadius = 16
        container.layer.borderWidth = 2
        container.layer.borderColor = ChromaticEssence.aurelianGlow.cgColor
        container.translatesAutoresizingMaskIntoConstraints = false
        return container
    }()

    private let stackContainer: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = DimensionalSpectrum.gridSpacing
        stack.alignment = .center
        stack.distribution = .fillEqually
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()

    // MARK: - Properties

    private var fragmentMatrix: [[PorcelainFragment]] = []
    private var tileMatrix: [[PorcelainTile]] = []
    private var gridDimension: Int = 5
    weak var delegate: TileTableauDelegate?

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
        addSubview(gridContainer)
        gridContainer.addSubview(stackContainer)

        NSLayoutConstraint.activate([
            gridContainer.topAnchor.constraint(equalTo: topAnchor),
            gridContainer.leadingAnchor.constraint(equalTo: leadingAnchor),
            gridContainer.trailingAnchor.constraint(equalTo: trailingAnchor),
            gridContainer.bottomAnchor.constraint(equalTo: bottomAnchor),

            stackContainer.topAnchor.constraint(equalTo: gridContainer.topAnchor, constant: 12),
            stackContainer.leadingAnchor.constraint(equalTo: gridContainer.leadingAnchor, constant: 12),
            stackContainer.trailingAnchor.constraint(equalTo: gridContainer.trailingAnchor, constant: -12),
            stackContainer.bottomAnchor.constraint(equalTo: gridContainer.bottomAnchor, constant: -12)
        ])
    }

    // MARK: - Grid Configuration

    func configureGrid(dimension: Int) {
        self.gridDimension = dimension
        reconstructGrid()
    }

    func populateWithTiles(_ matrix: [[PorcelainTile]]) {
        tileMatrix = matrix

        for (rowIndex, row) in matrix.enumerated() {
            for (colIndex, tile) in row.enumerated() {
                if rowIndex < fragmentMatrix.count && colIndex < fragmentMatrix[rowIndex].count {
                    fragmentMatrix[rowIndex][colIndex].bindTile(tile, atPosition: (rowIndex, colIndex))
                }
            }
        }
    }

    private func reconstructGrid() {
        // Clear existing fragments
        stackContainer.arrangedSubviews.forEach { $0.removeFromSuperview() }
        fragmentMatrix.removeAll()

        // Build new grid
        for rowIndex in 0..<gridDimension {
            let rowStack = UIStackView()
            rowStack.axis = .horizontal
            rowStack.spacing = DimensionalSpectrum.gridSpacing
            rowStack.alignment = .center
            rowStack.distribution = .fillEqually

            var rowFragments: [PorcelainFragment] = []

            for colIndex in 0..<gridDimension {
                let fragment = PorcelainFragment()
                fragment.delegate = self
                fragment.translatesAutoresizingMaskIntoConstraints = false
                rowStack.addArrangedSubview(fragment)
                rowFragments.append(fragment)

                // Bind placeholder tile initially
                let placeholderTile = PorcelainTile.stochasticGeneration()
                fragment.bindTile(placeholderTile, atPosition: (rowIndex, colIndex))
            }

            fragmentMatrix.append(rowFragments)
            stackContainer.addArrangedSubview(rowStack)
        }
    }

    // MARK: - Interaction Control

    func setInteractionEnabled(_ enabled: Bool) {
        fragmentMatrix.forEach { row in
            row.forEach { fragment in
                fragment.setInteractionEnabled(enabled)
            }
        }
    }

    // MARK: - Animation Methods

    func animateCorrectSelection(atRow row: Int, column: Int) {
        guard row < fragmentMatrix.count && column < fragmentMatrix[row].count else { return }
        fragmentMatrix[row][column].animateCorrectSelection()
    }

    func animateIncorrectSelection(atRow row: Int, column: Int) {
        guard row < fragmentMatrix.count && column < fragmentMatrix[row].count else { return }
        fragmentMatrix[row][column].animateIncorrectSelection()
    }

    func animateFullRefresh(completion: (() -> Void)? = nil) {
        let totalFragments = gridDimension * gridDimension
        var completedAnimations = 0

        for row in fragmentMatrix {
            for fragment in row {
                fragment.animateRefresh {
                    completedAnimations += 1
                    if completedAnimations == totalFragments {
                        completion?()
                    }
                }
            }
        }
    }

    func animateEntrance() {
        for (rowIndex, row) in fragmentMatrix.enumerated() {
            for (colIndex, fragment) in row.enumerated() {
                fragment.alpha = 0
                fragment.transform = CGAffineTransform(scaleX: 0.5, y: 0.5)

                let delay = Double(rowIndex + colIndex) * 0.03

                UIView.animate(
                    withDuration: 0.3,
                    delay: delay,
                    usingSpringWithDamping: 0.7,
                    initialSpringVelocity: 0.8,
                    options: []
                ) {
                    fragment.alpha = 1
                    fragment.transform = .identity
                }
            }
        }
    }
}

// MARK: - PorcelainFragmentDelegate
extension TileTableau: PorcelainFragmentDelegate {

    func fragmentWasTouched(_ fragment: PorcelainFragment) {
        guard let tile = fragment.boundTile else { return }
        delegate?.tableauDidSelectTile(tile, atPosition: fragment.gridPosition)
    }
}
