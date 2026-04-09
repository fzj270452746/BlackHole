import SpriteKit

// MARK: - Black Hole Player Sprite
/// The main player-controlled black hole that absorbs tiles
final class SingularitySprite: SKNode {

    // MARK: - Properties
    private(set) var absorptionRadius: CGFloat
    private let coreVisual: SKSpriteNode
    private let glowRing: SKShapeNode
    private let radiusIndicator: SKShapeNode
    private let pulseEmitter: SKShapeNode

    // MARK: - Constants
    private static let rotationKey = "coreRotation"
    private static let pulseKey = "glowPulse"

    // MARK: - Initialization
    init(radius: CGFloat) {
        self.absorptionRadius = radius

        // Core visual from asset
        let coreTexture = SKTexture(imageNamed: "blackhole_core")
        let coreSize = CGSize(width: radius * 1.2, height: radius * 1.2)
        coreVisual = SKSpriteNode(texture: coreTexture, size: coreSize)
        coreVisual.zPosition = 10

        // Outer glow ring
        glowRing = SKShapeNode(circleOfRadius: radius * 0.8)
        glowRing.strokeColor = SpectrumPalette.skColor(SpectrumPalette.stellarAmethyst).withAlphaComponent(0.5)
        glowRing.lineWidth = 2.0
        glowRing.fillColor = SpectrumPalette.skColor(SpectrumPalette.stellarAmethyst).withAlphaComponent(0.08)
        glowRing.zPosition = 8
        glowRing.glowWidth = 4

        // Absorption radius indicator
        radiusIndicator = SKShapeNode(circleOfRadius: radius)
        radiusIndicator.strokeColor = SpectrumPalette.skColor(SpectrumPalette.celestialAqua).withAlphaComponent(0.2)
        radiusIndicator.lineWidth = 1.0
        radiusIndicator.fillColor = .clear
        radiusIndicator.zPosition = 5

        // Pulse emitter ring
        pulseEmitter = SKShapeNode(circleOfRadius: radius * 0.6)
        pulseEmitter.strokeColor = SpectrumPalette.skColor(SpectrumPalette.solarFlare).withAlphaComponent(0.3)
        pulseEmitter.lineWidth = 1.5
        pulseEmitter.fillColor = .clear
        pulseEmitter.zPosition = 9

        super.init()

        self.name = "singularity"
        addChild(radiusIndicator)
        addChild(glowRing)
        addChild(pulseEmitter)
        addChild(coreVisual)

        configurePhysicsEnvelope()
        startAmbientAnimations()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) not implemented")
    }

    // MARK: - Physics
    private func configurePhysicsEnvelope() {
        let body = SKPhysicsBody(circleOfRadius: absorptionRadius)
        body.categoryBitMask = PhysicsStratum.singularity
        body.contactTestBitMask = PhysicsStratum.pebble | PhysicsStratum.coinage
        body.collisionBitMask = 0
        body.isDynamic = false
        body.affectedByGravity = false
        self.physicsBody = body
    }

    // MARK: - Ambient Animations
    private func startAmbientAnimations() {
        // Core rotation
        let rotateAction = SKAction.rotate(byAngle: -.pi * 2, duration: 8.0)
        coreVisual.run(SKAction.repeatForever(rotateAction), withKey: SingularitySprite.rotationKey)

        // Glow pulse
        let scaleUp = SKAction.scale(to: 1.1, duration: 1.2)
        scaleUp.timingMode = .easeInEaseOut
        let scaleDown = SKAction.scale(to: 0.95, duration: 1.2)
        scaleDown.timingMode = .easeInEaseOut
        let pulseSequence = SKAction.sequence([scaleUp, scaleDown])
        glowRing.run(SKAction.repeatForever(pulseSequence), withKey: SingularitySprite.pulseKey)

        // Pulse ring expand
        let expandAction = SKAction.scale(to: 1.3, duration: 1.5)
        let fadeOut = SKAction.fadeAlpha(to: 0.05, duration: 1.5)
        let reset = SKAction.group([SKAction.scale(to: 0.8, duration: 0),
                                    SKAction.fadeAlpha(to: 0.3, duration: 0)])
        let pulseWave = SKAction.sequence([
            SKAction.group([expandAction, fadeOut]),
            reset
        ])
        pulseEmitter.run(SKAction.repeatForever(pulseWave))
    }

    // MARK: - Relocate
    func relocateTo(_ point: CGPoint) {
        position = point
    }

    // MARK: - Radius Update
    func upgradeAbsorptionRadius(to newRadius: CGFloat) {
        absorptionRadius = newRadius

        // Update visual elements
        coreVisual.run(SKAction.resize(toWidth: newRadius * 1.2,
                                        height: newRadius * 1.2,
                                        duration: 0.3))

        // Rebuild rings
        let newGlow = UIBezierPath(arcCenter: .zero, radius: newRadius * 0.8,
                                    startAngle: 0, endAngle: .pi * 2, clockwise: true)
        glowRing.path = newGlow.cgPath

        let newIndicator = UIBezierPath(arcCenter: .zero, radius: newRadius,
                                         startAngle: 0, endAngle: .pi * 2, clockwise: true)
        radiusIndicator.path = newIndicator.cgPath

        // Update physics
        physicsBody = nil
        configurePhysicsEnvelope()
    }

    // MARK: - Absorption Flash Effect
    func flashOnAbsorption() {
        let flash = SKAction.sequence([
            SKAction.run { [weak self] in
                self?.glowRing.strokeColor = SpectrumPalette.skColor(SpectrumPalette.celestialAqua)
                self?.glowRing.glowWidth = 8
            },
            SKAction.wait(forDuration: 0.15),
            SKAction.run { [weak self] in
                self?.glowRing.strokeColor = SpectrumPalette.skColor(SpectrumPalette.stellarAmethyst).withAlphaComponent(0.5)
                self?.glowRing.glowWidth = 4
            }
        ])
        run(flash)
    }

    // MARK: - Overload Warning
    func displayOverloadWarning() {
        let redFlash = SKAction.sequence([
            SKAction.run { [weak self] in
                self?.glowRing.strokeColor = .red
                self?.glowRing.glowWidth = 12
            },
            SKAction.wait(forDuration: 0.1),
            SKAction.run { [weak self] in
                self?.glowRing.strokeColor = SpectrumPalette.skColor(SpectrumPalette.stellarAmethyst).withAlphaComponent(0.5)
                self?.glowRing.glowWidth = 4
            }
        ])
        run(SKAction.repeat(redFlash, count: 3))
    }
}
