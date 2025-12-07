//
//  CeramicPalette.swift
//  SignalLight
//
//  Theme configuration and color palette for the game
//

import UIKit

// MARK: - Chromatic Essence (Color Palette)
struct ChromaticEssence {

    // Primary background - deep mahjong table green
    static let verdantAbyss = UIColor(red: 0.08, green: 0.18, blue: 0.12, alpha: 1.0)

    // Secondary background - darker variant
    static let obsidianVeil = UIColor(red: 0.05, green: 0.10, blue: 0.08, alpha: 1.0)

    // Card/Panel background
    static let ivoryMist = UIColor(red: 0.95, green: 0.93, blue: 0.88, alpha: 1.0)

    // Accent gold - mahjong theme
    static let aurelianGlow = UIColor(red: 0.85, green: 0.65, blue: 0.20, alpha: 1.0)

    // Button primary
    static let vermillionFlare = UIColor(red: 0.85, green: 0.25, blue: 0.20, alpha: 1.0)

    // Button secondary
    static let jadeWhisper = UIColor(red: 0.20, green: 0.60, blue: 0.40, alpha: 1.0)

    // Text primary
    static let ebonyInk = UIColor(red: 0.15, green: 0.12, blue: 0.10, alpha: 1.0)

    // Text secondary
    static let slateEcho = UIColor(red: 0.45, green: 0.42, blue: 0.38, alpha: 1.0)

    // Signal colors
    static let crimsonBeacon = UIColor(red: 0.90, green: 0.22, blue: 0.21, alpha: 1.0)
    static let amberLantern = UIColor(red: 0.95, green: 0.75, blue: 0.20, alpha: 1.0)
    static let emeraldRadiance = UIColor(red: 0.18, green: 0.75, blue: 0.35, alpha: 1.0)

    // Inactive/Normal state
    static let dormantShade = UIColor(red: 0.35, green: 0.35, blue: 0.35, alpha: 1.0)

    // Success/Correct
    static let triumphantGlow = UIColor(red: 0.30, green: 0.78, blue: 0.45, alpha: 1.0)

    // Error/Wrong
    static let perilousRose = UIColor(red: 0.92, green: 0.30, blue: 0.30, alpha: 1.0)

    // Leaderboard podium colors
    static let goldMedallion = UIColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1.0)
    static let silverCrest = UIColor(red: 0.75, green: 0.75, blue: 0.78, alpha: 1.0)
    static let bronzeEmblem = UIColor(red: 0.80, green: 0.50, blue: 0.20, alpha: 1.0)

    // Gradient colors for backgrounds
    static let twilightGradientStart = UIColor(red: 0.12, green: 0.22, blue: 0.18, alpha: 1.0)
    static let twilightGradientEnd = UIColor(red: 0.06, green: 0.12, blue: 0.10, alpha: 1.0)
}

// MARK: - Dimensional Constants
struct DimensionalSpectrum {

    // Tile dimensions
    static let tileCornerArc: CGFloat = 8.0
    static let tileShadowBlur: CGFloat = 4.0
    static let tilePadding: CGFloat = 4.0

    // Button dimensions
    static let buttonCornerArc: CGFloat = 16.0
    static let buttonElevation: CGFloat = 6.0
    static let buttonVerticalPadding: CGFloat = 16.0
    static let buttonHorizontalPadding: CGFloat = 32.0

    // Signal light dimensions
    static let signalDiameter: CGFloat = 50.0
    static let signalSpacing: CGFloat = 20.0
    static let signalContainerHeight: CGFloat = 80.0

    // Grid dimensions
    static let challengeGridSize: Int = 5
    static let timeGridSize: Int = 6
    static let gridSpacing: CGFloat = 8.0

    // Animation durations
    static let flickerInterval: TimeInterval = 0.3
    static let tileFlipDuration: TimeInterval = 0.25
    static let scorePulseDuration: TimeInterval = 0.15

    // Game constants
    static let minimumSignalDuration: Int = 8
    static let maximumSignalDuration: Int = 20
    static let flickerThreshold: Int = 3
    static let timeModeLimit: Int = 90

    // Screen adaptation
    static func adaptiveValue(forPhone: CGFloat, forPad: CGFloat) -> CGFloat {
        return UIDevice.current.userInterfaceIdiom == .pad ? forPad : forPhone
    }

    static var screenPadding: CGFloat {
        return adaptiveValue(forPhone: 20, forPad: 40)
    }

    static var titleFontSize: CGFloat {
        return adaptiveValue(forPhone: 32, forPad: 44)
    }

    static var subtitleFontSize: CGFloat {
        return adaptiveValue(forPhone: 18, forPad: 24)
    }

    static var bodyFontSize: CGFloat {
        return adaptiveValue(forPhone: 16, forPad: 20)
    }

    static var scoreFontSize: CGFloat {
        return adaptiveValue(forPhone: 36, forPad: 48)
    }
}

// MARK: - Typography Artifacts
struct TypographyArtifacts {

    static func monumentalTitle() -> UIFont {
        return UIFont.systemFont(ofSize: DimensionalSpectrum.titleFontSize, weight: .black)
    }

    static func prominentHeading() -> UIFont {
        return UIFont.systemFont(ofSize: DimensionalSpectrum.subtitleFontSize, weight: .bold)
    }

    static func standardProse() -> UIFont {
        return UIFont.systemFont(ofSize: DimensionalSpectrum.bodyFontSize, weight: .medium)
    }

    static func numericalDisplay() -> UIFont {
        return UIFont.monospacedDigitSystemFont(ofSize: DimensionalSpectrum.scoreFontSize, weight: .bold)
    }

    static func compactLabel() -> UIFont {
        return UIFont.systemFont(ofSize: 14, weight: .semibold)
    }

    static func delicateCaption() -> UIFont {
        return UIFont.systemFont(ofSize: 12, weight: .regular)
    }
}
