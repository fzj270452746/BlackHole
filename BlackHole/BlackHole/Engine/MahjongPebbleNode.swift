import SpriteKit

// MARK: - Mahjong Tile Sprite Node
/// Represents a single mahjong tile falling in the game scene
final class MahjongPebbleNode: SKSpriteNode {

    // MARK: - Properties
    let pebbleIdentity: PebbleIdentity
    private(set) var isBeingAbsorbed: Bool = false
    private(set) var hasBeenConsumed: Bool = false

    // MARK: - Visual Constants
    private static let glimmerActionKey = "pebbleGlimmer"

    // MARK: - Initialization
    init(identity: PebbleIdentity, dimension: CGSize) {
        self.pebbleIdentity = identity

        let texture = SKTexture(imageNamed: identity.assetName)
        super.init(texture: texture, color: .clear, size: dimension)

        self.name = "pebble_\(identity.assetName)"
        configurePhysicsEnvelope(dimension: dimension)
        applyVisualPolish()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) not implemented")
    }

    // MARK: - Physics Configuration
    private func configurePhysicsEnvelope(dimension: CGSize) {
        let physicsFrame = CGSize(width: dimension.width * 0.85,
                                  height: dimension.height * 0.85)
        physicsBody = SKPhysicsBody(rectangleOf: physicsFrame)
        physicsBody?.categoryBitMask = PhysicsStratum.pebble
        physicsBody?.contactTestBitMask = PhysicsStratum.singularity
        physicsBody?.collisionBitMask = PhysicsStratum.boundary | PhysicsStratum.pebble
        physicsBody?.restitution = 0.3
        physicsBody?.friction = 0.2
        physicsBody?.linearDamping = 0.5
        physicsBody?.allowsRotation = true
        physicsBody?.mass = 0.1
    }

    // MARK: - Visual Polish
    private func applyVisualPolish() {
        // Subtle shadow
        let shadowNode = SKSpriteNode(color: UIColor.black.withAlphaComponent(0.3),
                                      size: CGSize(width: size.width * 1.05,
                                                   height: size.height * 1.05))
        shadowNode.position = CGPoint(x: 2, y: -2)
        shadowNode.zPosition = -1
        shadowNode.blendMode = .alpha
        addChild(shadowNode)
    }

    // MARK: - Absorption Animation
    func initiateAbsorption(toward target: CGPoint, completion: @escaping () -> Void) {
        guard !isBeingAbsorbed else { return }
        isBeingAbsorbed = true
        physicsBody = nil

        let moveAction = SKAction.move(to: target, duration: 0.25)
        moveAction.timingMode = .easeIn
        let shrinkAction = SKAction.scale(to: 0.1, duration: 0.25)
        let spinAction = SKAction.rotate(byAngle: .pi * 2, duration: 0.25)
        let fadeAction = SKAction.fadeAlpha(to: 0, duration: 0.2)

        let groupAction = SKAction.group([moveAction, shrinkAction, spinAction, fadeAction])
        run(groupAction) { [weak self] in
            self?.hasBeenConsumed = true
            completion()
        }
    }

    // MARK: - Explosion Animation
    func detonateWithFlash(flashColor: UIColor, completion: @escaping () -> Void) {
        physicsBody = nil

        let flashOverlay = SKSpriteNode(color: flashColor, size: self.size)
        flashOverlay.alpha = 0
        flashOverlay.zPosition = 1
        addChild(flashOverlay)

        let flashIn = SKAction.fadeAlpha(to: 0.8, duration: 0.1)
        let flashOut = SKAction.fadeAlpha(to: 0, duration: 0.1)
        flashOverlay.run(SKAction.sequence([flashIn, flashOut]))

        let expandAction = SKAction.scale(to: 1.5, duration: 0.2)
        let fadeAction = SKAction.fadeAlpha(to: 0, duration: 0.2)
        let group = SKAction.group([expandAction, fadeAction])

        run(group) {
            completion()
        }
    }

    // MARK: - Glimmer Effect
    func enableGlimmerEffect() {
        guard action(forKey: MahjongPebbleNode.glimmerActionKey) == nil else { return }

        let glimmerUp = SKAction.fadeAlpha(to: 1.0, duration: 0.6)
        let glimmerDown = SKAction.fadeAlpha(to: 0.8, duration: 0.6)
        let sequence = SKAction.sequence([glimmerUp, glimmerDown])
        run(SKAction.repeatForever(sequence), withKey: MahjongPebbleNode.glimmerActionKey)
    }
}

// MARK: - Physics Categories
struct PhysicsStratum {
    static let singularity: UInt32 = 0x1 << 0
    static let pebble: UInt32      = 0x1 << 1
    static let boundary: UInt32    = 0x1 << 2
    static let coinage: UInt32     = 0x1 << 3
}
