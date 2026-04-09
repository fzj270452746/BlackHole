import UIKit
import SpriteKit

// MARK: - Centralized Color and Style Definitions
/// Rich, vibrant palette designed for a visually appealing puzzle game
struct SpectrumPalette {

    // MARK: - Primary Chromatic Anchors
    static let abyssCore = UIColor(red: 0.05, green: 0.02, blue: 0.15, alpha: 1.0)
    static let nebulaCrust = UIColor(red: 0.12, green: 0.06, blue: 0.28, alpha: 1.0)
    static let cosmicVeil = UIColor(red: 0.08, green: 0.04, blue: 0.22, alpha: 0.85)

    // MARK: - Accent Spectrum
    static let solarFlare = UIColor(red: 1.0, green: 0.56, blue: 0.0, alpha: 1.0)
    static let celestialAqua = UIColor(red: 0.0, green: 0.87, blue: 0.97, alpha: 1.0)
    static let stellarAmethyst = UIColor(red: 0.69, green: 0.33, blue: 0.97, alpha: 1.0)
    static let novaRose = UIColor(red: 1.0, green: 0.34, blue: 0.55, alpha: 1.0)
    static let verdantPulse = UIColor(red: 0.18, green: 0.87, blue: 0.44, alpha: 1.0)
    static let goldenEther = UIColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1.0)

    // MARK: - UI Surface Colors
    static let panelSubstrate = UIColor(red: 0.10, green: 0.07, blue: 0.25, alpha: 0.92)
    static let panelBorderGlow = UIColor(red: 0.45, green: 0.30, blue: 0.85, alpha: 0.6)
    static let buttonPrimary = UIColor(red: 0.55, green: 0.20, blue: 0.95, alpha: 1.0)
    static let buttonHighlight = UIColor(red: 0.70, green: 0.40, blue: 1.0, alpha: 1.0)
    static let buttonDanger = UIColor(red: 0.95, green: 0.25, blue: 0.35, alpha: 1.0)
    static let buttonSuccess = UIColor(red: 0.15, green: 0.78, blue: 0.42, alpha: 1.0)

    // MARK: - Text Colors
    static let luminousText = UIColor.white
    static let fadedText = UIColor(white: 1.0, alpha: 0.65)
    static let accentText = UIColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1.0)

    // MARK: - Score Flash Colors
    static let pairFlash = UIColor(red: 0.3, green: 0.85, blue: 1.0, alpha: 1.0)
    static let sequenceFlash = UIColor(red: 1.0, green: 0.65, blue: 0.0, alpha: 1.0)
    static let tripleFlash = UIColor(red: 1.0, green: 0.2, blue: 0.5, alpha: 1.0)

    // MARK: - Gradient Factories
    static func cosmicGradientColors() -> [CGColor] {
        return [
            UIColor(red: 0.05, green: 0.0, blue: 0.2, alpha: 1.0).cgColor,
            UIColor(red: 0.15, green: 0.05, blue: 0.35, alpha: 1.0).cgColor,
            UIColor(red: 0.08, green: 0.02, blue: 0.18, alpha: 1.0).cgColor
        ]
    }

    static func buttonGradientColors() -> [CGColor] {
        return [
            buttonPrimary.cgColor,
            buttonHighlight.cgColor
        ]
    }

    static func dangerGradientColors() -> [CGColor] {
        return [
            UIColor(red: 0.95, green: 0.25, blue: 0.35, alpha: 1.0).cgColor,
            UIColor(red: 0.85, green: 0.15, blue: 0.25, alpha: 1.0).cgColor
        ]
    }

    // MARK: - SpriteKit Color Conversions
    static func skColor(_ uiColor: UIColor) -> SKColor {
        return SKColor(cgColor: uiColor.cgColor)
    }

    // MARK: - Dynamic Button Styling
    static func applyNebulousStyle(to button: UIButton, fontSize: CGFloat = 18) {
        button.backgroundColor = buttonPrimary
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: fontSize, weight: .bold)
        button.layer.cornerRadius = ProportionAnchorKit.adaptiveUnit(14)
        button.layer.borderWidth = 1.5
        button.layer.borderColor = panelBorderGlow.cgColor
        button.clipsToBounds = true

        button.layer.shadowColor = stellarAmethyst.cgColor
        button.layer.shadowOffset = CGSize(width: 0, height: 3)
        button.layer.shadowRadius = 8
        button.layer.shadowOpacity = 0.5
        button.layer.masksToBounds = false
    }

    static func applyEtherealStyle(to view: UIView) {
        view.backgroundColor = panelSubstrate
        view.layer.cornerRadius = ProportionAnchorKit.adaptiveUnit(16)
        view.layer.borderWidth = 1.5
        view.layer.borderColor = panelBorderGlow.cgColor

        view.layer.shadowColor = stellarAmethyst.cgColor
        view.layer.shadowOffset = CGSize(width: 0, height: 4)
        view.layer.shadowRadius = 12
        view.layer.shadowOpacity = 0.35
        view.layer.masksToBounds = false
    }
}
