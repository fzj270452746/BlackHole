import SpriteKit

// MARK: - Coin Sprite Node
/// Collectible coin that awards currency when absorbed
final class EtherealCoinNode: SKSpriteNode {

    private(set) var hasBeenCollected: Bool = false

    init(dimension: CGFloat) {
        // Create a golden coin visual since we may not have the asset
        let coinSize = CGSize(width: dimension, height: dimension)
        super.init(texture: nil, color: .clear, size: coinSize)

        self.name = "etherealCoin"
        buildCoinVisual(dimension: dimension)
        configurePhysicsEnvelope(dimension: dimension)
        startSpinAnimation()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) not implemented")
    }

    private func buildCoinVisual(dimension: CGFloat) {
        let coinBody = SKShapeNode(circleOfRadius: dimension * 0.4)
        coinBody.fillColor = SpectrumPalette.skColor(SpectrumPalette.goldenEther)
        coinBody.strokeColor = SpectrumPalette.skColor(
            UIColor(red: 0.85, green: 0.65, blue: 0.0, alpha: 1.0))
        coinBody.lineWidth = 2
        coinBody.glowWidth = 3
        coinBody.zPosition = 1
        addChild(coinBody)

        let dollarLabel = SKLabelNode(text: "$")
        dollarLabel.fontName = "Helvetica-Bold"
        dollarLabel.fontSize = dimension * 0.4
        dollarLabel.fontColor = SpectrumPalette.skColor(
            UIColor(red: 0.6, green: 0.4, blue: 0.0, alpha: 1.0))
        dollarLabel.verticalAlignmentMode = .center
        dollarLabel.horizontalAlignmentMode = .center
        dollarLabel.zPosition = 2
        addChild(dollarLabel)
    }

    private func configurePhysicsEnvelope(dimension: CGFloat) {
        physicsBody = SKPhysicsBody(circleOfRadius: dimension * 0.4)
        physicsBody?.categoryBitMask = PhysicsStratum.coinage
        physicsBody?.contactTestBitMask = PhysicsStratum.singularity
        physicsBody?.collisionBitMask = PhysicsStratum.boundary
        physicsBody?.restitution = 0.4
        physicsBody?.friction = 0.2
        physicsBody?.linearDamping = 0.5
        physicsBody?.mass = 0.05
    }

    private func startSpinAnimation() {
        let scaleX1 = SKAction.scaleX(to: 0.3, duration: 0.4)
        let scaleX2 = SKAction.scaleX(to: 1.0, duration: 0.4)
        let sequence = SKAction.sequence([scaleX1, scaleX2])
        run(SKAction.repeatForever(sequence))
    }

    func collectWithEffect(completion: @escaping () -> Void) {
        guard !hasBeenCollected else { return }
        hasBeenCollected = true
        physicsBody = nil

        let moveUp = SKAction.moveBy(x: 0, y: 30, duration: 0.3)
        let scale = SKAction.scale(to: 1.5, duration: 0.2)
        let fade = SKAction.fadeOut(withDuration: 0.2)

        let group = SKAction.group([moveUp, SKAction.sequence([scale, fade])])
        run(group) {
            completion()
        }
    }
}
