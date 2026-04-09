import SpriteKit

// MARK: - Visual Effects Factory
/// Creates particle effects, explosions, and visual feedback elements
final class CelestialEffectsForge {

    // MARK: - Explosion Effects
    static func spawnSmallDetonation(at position: CGPoint, in scene: SKScene) {
        let emitter = createRadialBurst(
            color: SpectrumPalette.skColor(SpectrumPalette.pairFlash),
            particleCount: 12,
            radius: 40
        )
        emitter.position = position
        emitter.zPosition = 100
        scene.addChild(emitter)

        let ring = SKShapeNode(circleOfRadius: 5)
        ring.position = position
        ring.strokeColor = SpectrumPalette.skColor(SpectrumPalette.pairFlash)
        ring.lineWidth = 2
        ring.fillColor = .clear
        ring.zPosition = 99
        ring.glowWidth = 3
        scene.addChild(ring)

        let expandRing = SKAction.scale(to: 4, duration: 0.3)
        let fadeRing = SKAction.fadeOut(withDuration: 0.3)
        ring.run(SKAction.group([expandRing, fadeRing])) {
            ring.removeFromParent()
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            emitter.removeFromParent()
        }
    }

    static func spawnLargeDetonation(at position: CGPoint, in scene: SKScene) {
        let emitter = createRadialBurst(
            color: SpectrumPalette.skColor(SpectrumPalette.sequenceFlash),
            particleCount: 24,
            radius: 80
        )
        emitter.position = position
        emitter.zPosition = 100
        scene.addChild(emitter)

        // Double ring
        for i in 0..<2 {
            let ring = SKShapeNode(circleOfRadius: 8)
            ring.position = position
            ring.strokeColor = SpectrumPalette.skColor(SpectrumPalette.sequenceFlash)
            ring.lineWidth = 3
            ring.fillColor = .clear
            ring.zPosition = 99
            ring.glowWidth = 5
            scene.addChild(ring)

            let delay = SKAction.wait(forDuration: Double(i) * 0.15)
            let expand = SKAction.scale(to: 6, duration: 0.4)
            let fade = SKAction.fadeOut(withDuration: 0.4)
            ring.run(SKAction.sequence([delay, SKAction.group([expand, fade])])) {
                ring.removeFromParent()
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            emitter.removeFromParent()
        }
    }

    static func spawnFullScreenDetonation(in scene: SKScene) {
        let flash = SKSpriteNode(color: SpectrumPalette.skColor(SpectrumPalette.tripleFlash).withAlphaComponent(0.4),
                                 size: scene.size)
        flash.position = CGPoint(x: scene.size.width / 2, y: scene.size.height / 2)
        flash.zPosition = 200
        flash.alpha = 0
        scene.addChild(flash)

        let flashIn = SKAction.fadeAlpha(to: 0.6, duration: 0.1)
        let flashOut = SKAction.fadeAlpha(to: 0, duration: 0.4)
        flash.run(SKAction.sequence([flashIn, flashOut])) {
            flash.removeFromParent()
        }

        // Radial particles from center
        let center = CGPoint(x: scene.size.width / 2, y: scene.size.height / 2)
        let emitter = createRadialBurst(
            color: SpectrumPalette.skColor(SpectrumPalette.tripleFlash),
            particleCount: 40,
            radius: 150
        )
        emitter.position = center
        emitter.zPosition = 201
        scene.addChild(emitter)

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            emitter.removeFromParent()
        }
    }

    // MARK: - Score Popup
    static func spawnScorePopup(_ text: String, color: UIColor, at position: CGPoint, in scene: SKScene) {
        let label = SKLabelNode(text: text)
        label.fontName = "Helvetica-Bold"
        label.fontSize = ProportionAnchorKit.adaptiveFont(22)
        label.fontColor = SpectrumPalette.skColor(color)
        label.position = position
        label.zPosition = 150
        label.alpha = 0

        let shadow = SKLabelNode(text: text)
        shadow.fontName = "Helvetica-Bold"
        shadow.fontSize = ProportionAnchorKit.adaptiveFont(22)
        shadow.fontColor = .black
        shadow.alpha = 0.5
        shadow.position = CGPoint(x: 1.5, y: -1.5)
        shadow.zPosition = -1
        label.addChild(shadow)

        scene.addChild(label)

        let fadeIn = SKAction.fadeIn(withDuration: 0.1)
        let moveUp = SKAction.moveBy(x: 0, y: 50, duration: 0.8)
        let scaleUp = SKAction.scale(to: 1.3, duration: 0.2)
        let scaleDown = SKAction.scale(to: 1.0, duration: 0.6)
        let fadeOut = SKAction.fadeOut(withDuration: 0.3)

        let group = SKAction.group([
            moveUp,
            SKAction.sequence([fadeIn, SKAction.wait(forDuration: 0.4), fadeOut]),
            SKAction.sequence([scaleUp, scaleDown])
        ])

        label.run(group) {
            label.removeFromParent()
        }
    }

    // MARK: - Combo Label
    static func spawnComboLabel(_ text: String, color: UIColor, in scene: SKScene) {
        let label = SKLabelNode(text: text)
        label.fontName = "Helvetica-Bold"
        label.fontSize = ProportionAnchorKit.adaptiveFont(36)
        label.fontColor = SpectrumPalette.skColor(color)
        label.position = CGPoint(x: scene.size.width / 2, y: scene.size.height * 0.6)
        label.zPosition = 200
        label.alpha = 0
        label.setScale(0.3)
        scene.addChild(label)

        let appear = SKAction.group([
            SKAction.fadeIn(withDuration: 0.15),
            SKAction.scale(to: 1.2, duration: 0.2)
        ])
        let settle = SKAction.scale(to: 1.0, duration: 0.1)
        let hold = SKAction.wait(forDuration: 0.5)
        let disappear = SKAction.group([
            SKAction.fadeOut(withDuration: 0.3),
            SKAction.scale(to: 0.5, duration: 0.3)
        ])

        label.run(SKAction.sequence([appear, settle, hold, disappear])) {
            label.removeFromParent()
        }
    }

    // MARK: - Coin Collection Effect
    static func spawnCoinCollectionBurst(at position: CGPoint, in scene: SKScene) {
        let emitter = createRadialBurst(
            color: SpectrumPalette.skColor(SpectrumPalette.goldenEther),
            particleCount: 8,
            radius: 30
        )
        emitter.position = position
        emitter.zPosition = 100
        scene.addChild(emitter)

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            emitter.removeFromParent()
        }
    }

    // MARK: - Capacity Warning
    static func spawnCapacityWarning(in scene: SKScene) {
        let warningBorder = SKShapeNode(rectOf: scene.size)
        warningBorder.position = CGPoint(x: scene.size.width / 2, y: scene.size.height / 2)
        warningBorder.strokeColor = .red
        warningBorder.lineWidth = 4
        warningBorder.fillColor = SKColor.red.withAlphaComponent(0.08)
        warningBorder.zPosition = 180
        warningBorder.alpha = 0
        scene.addChild(warningBorder)

        let flashIn = SKAction.fadeAlpha(to: 0.7, duration: 0.15)
        let flashOut = SKAction.fadeAlpha(to: 0, duration: 0.15)
        let flash = SKAction.sequence([flashIn, flashOut])
        warningBorder.run(SKAction.sequence([flash, flash, flash])) {
            warningBorder.removeFromParent()
        }
    }

    // MARK: - Private Helpers
    private static func createRadialBurst(color: SKColor, particleCount: Int, radius: CGFloat) -> SKNode {
        let container = SKNode()

        for i in 0..<particleCount {
            let angle = (CGFloat(i) / CGFloat(particleCount)) * .pi * 2
            let particle = SKShapeNode(circleOfRadius: CGFloat.random(in: 2...4))
            particle.fillColor = color
            particle.strokeColor = .clear
            particle.glowWidth = 2
            particle.position = .zero
            particle.zPosition = 1
            container.addChild(particle)

            let dx = cos(angle) * radius * CGFloat.random(in: 0.6...1.2)
            let dy = sin(angle) * radius * CGFloat.random(in: 0.6...1.2)
            let duration = Double.random(in: 0.3...0.6)

            let moveAction = SKAction.moveBy(x: dx, y: dy, duration: duration)
            moveAction.timingMode = .easeOut
            let fadeAction = SKAction.fadeOut(withDuration: duration)
            let shrinkAction = SKAction.scale(to: 0.1, duration: duration)

            particle.run(SKAction.group([moveAction, fadeAction, shrinkAction])) {
                particle.removeFromParent()
            }
        }

        return container
    }
}
