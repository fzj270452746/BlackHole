import UIKit
import SpriteKit

// MARK: - Adaptive Layout Utility for Multi-Device Support
/// Provides proportional scaling anchors for consistent UI across iPhone/iPad
struct ProportionAnchorKit {

    // MARK: - Blueprint Reference
    private static let blueprintWidth: CGFloat = 375.0
    private static let blueprintHeight: CGFloat = 812.0

    // MARK: - Viewport Dimensions
    static var viewportExtent: CGSize {
        return UIScreen.main.bounds.size
    }

    static var horizonScale: CGFloat {
        return viewportExtent.width / blueprintWidth
    }

    static var meridianScale: CGFloat {
        return viewportExtent.height / blueprintHeight
    }

    static var uniformScale: CGFloat {
        return min(horizonScale, meridianScale)
    }

    // MARK: - Proportional Calculations
    static func horizonSpan(_ fraction: CGFloat) -> CGFloat {
        return viewportExtent.width * fraction
    }

    static func meridianSpan(_ fraction: CGFloat) -> CGFloat {
        return viewportExtent.height * fraction
    }

    static func adaptiveUnit(_ baseValue: CGFloat) -> CGFloat {
        return baseValue * uniformScale
    }

    static func adaptiveFont(_ baseSize: CGFloat) -> CGFloat {
        return max(baseSize * uniformScale, 10)
    }

    // MARK: - Safe Area Insets
    static var safeAreaMargins: UIEdgeInsets {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first {
            return window.safeAreaInsets
        }
        return .zero
    }

    // MARK: - Device Detection
    static var isTabletCompatMode: Bool {
        return UIDevice.current.userInterfaceIdiom == .pad
    }

    static var displayNotchPresent: Bool {
        return safeAreaMargins.top > 20
    }

    // MARK: - Scene Scaling for SpriteKit
    static func sceneProportions(for canvasSize: CGSize) -> CGSize {
        let aspectRatio = canvasSize.width / canvasSize.height
        let targetRatio: CGFloat = 9.0 / 16.0

        if aspectRatio > targetRatio {
            // Wider display (iPad compat) — pillarbox
            let adjustedWidth = canvasSize.height * targetRatio
            return CGSize(width: adjustedWidth, height: canvasSize.height)
        }
        return canvasSize
    }

    // MARK: - Tile Dimensions
    static func pebbleDimension(columnsVisible: Int = 6) -> CGSize {
        let availableWidth = viewportExtent.width * 0.9
        let sideLength = availableWidth / CGFloat(columnsVisible)
        return CGSize(width: sideLength, height: sideLength * 1.3)
    }
}
