import SpriteKit

// MARK: - Collected Hand Visual Display
/// Shows the tiles currently held by the black hole at the bottom of the screen
final class CelestialHandDisplay: SKNode {

    // MARK: - Configuration
    private let sceneWidth: CGFloat
    private let sceneHeight: CGFloat
    private let slotDimension: CGSize
    private let maxVisibleSlots: Int = 10

    // MARK: - Visual Elements
    private let backdropPanel: SKShapeNode
    private let titleLabel: SKLabelNode
    private var tileSlots: [SKSpriteNode] = []

    // MARK: - Layout Constants
    private let panelHeight: CGFloat
    private let panelY: CGFloat
    private let tileSpacing: CGFloat = 4
    private let tilePadding: CGFloat = 8

    // MARK: - Initialization
    init(sceneSize: CGSize) {
        self.sceneWidth = sceneSize.width
        self.sceneHeight = sceneSize.height

        // Calculate slot size based on screen width — fit maxVisibleSlots plus padding
        let availableWidth = sceneSize.width - 32
        let slotWidth = min((availableWidth - CGFloat(maxVisibleSlots - 1) * 4 - 16) / CGFloat(maxVisibleSlots), 42)
        let slotHeight = slotWidth * 1.3
        self.slotDimension = CGSize(width: slotWidth, height: slotHeight)

        // Panel layout
        panelHeight = slotHeight + 36
        panelY = 10 + panelHeight / 2

        // Backdrop panel
        let panelSize = CGSize(width: sceneSize.width - 16, height: panelHeight)
        backdropPanel = SKShapeNode(rectOf: panelSize, cornerRadius: 12)
        backdropPanel.fillColor = SKColor(red: 0.08, green: 0.04, blue: 0.22, alpha: 0.85)
        backdropPanel.strokeColor = SKColor(red: 0.45, green: 0.30, blue: 0.85, alpha: 0.5)
        backdropPanel.lineWidth = 1.5
        backdropPanel.position = CGPoint(x: sceneSize.width / 2, y: panelY)

        // Title label
        titleLabel = SKLabelNode(text: "HAND")
        titleLabel.fontName = "Helvetica-Bold"
        titleLabel.fontSize = ProportionAnchorKit.adaptiveFont(10)
        titleLabel.fontColor = SKColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 0.5)
        titleLabel.horizontalAlignmentMode = .center
        titleLabel.verticalAlignmentMode = .top
        titleLabel.position = CGPoint(x: sceneSize.width / 2, y: panelY + panelHeight / 2 - 4)

        super.init()

        self.zPosition = 400
        addChild(backdropPanel)
        addChild(titleLabel)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) not implemented")
    }

    // MARK: - Refresh Hand Display
    func refreshHand(_ hand: [PebbleIdentity]) {
        // Remove old tile nodes
        for slot in tileSlots {
            slot.removeFromParent()
        }
        tileSlots.removeAll()

        guard !hand.isEmpty else {
            titleLabel.text = "HAND"
            return
        }

        titleLabel.text = "HAND (\(hand.count))"

        // Sort hand by suit then face value for cleaner display
        let sortedHand = hand.sorted { $0.sortingIndex < $1.sortingIndex }

        // Calculate layout — center tiles in the panel
        let displayCount = min(sortedHand.count, maxVisibleSlots)
        let totalWidth = CGFloat(displayCount) * slotDimension.width + CGFloat(displayCount - 1) * tileSpacing
        let startX = (sceneWidth - totalWidth) / 2 + slotDimension.width / 2

        for i in 0..<displayCount {
            let identity = sortedHand[i]
            let texture = SKTexture(imageNamed: identity.assetName)
            let tileNode = SKSpriteNode(texture: texture, size: slotDimension)
            tileNode.position = CGPoint(
                x: startX + CGFloat(i) * (slotDimension.width + tileSpacing),
                y: panelY - 4
            )
            tileNode.zPosition = 401

            addChild(tileNode)
            tileSlots.append(tileNode)
        }

        // If more tiles than visible slots, show overflow indicator
        if sortedHand.count > maxVisibleSlots {
            let overflowLabel = SKLabelNode(text: "+\(sortedHand.count - maxVisibleSlots)")
            overflowLabel.fontName = "Helvetica-Bold"
            overflowLabel.fontSize = ProportionAnchorKit.adaptiveFont(11)
            overflowLabel.fontColor = SpectrumPalette.skColor(SpectrumPalette.solarFlare)
            overflowLabel.horizontalAlignmentMode = .left
            overflowLabel.verticalAlignmentMode = .center
            overflowLabel.position = CGPoint(
                x: startX + CGFloat(displayCount) * (slotDimension.width + tileSpacing),
                y: panelY - 4
            )
            overflowLabel.zPosition = 401
            overflowLabel.name = "overflowIndicator"
            addChild(overflowLabel)
            // Use tileSlots to track for cleanup — wrap in a dummy sprite
        }
    }

    // MARK: - Animate New Tile Entry
    func animateNewTileEntry(identity: PebbleIdentity, fromPosition: CGPoint) {
        let texture = SKTexture(imageNamed: identity.assetName)
        let flyingTile = SKSpriteNode(texture: texture, size: slotDimension)
        flyingTile.position = fromPosition
        flyingTile.zPosition = 500
        flyingTile.alpha = 0.8
        flyingTile.setScale(0.5)
        addChild(flyingTile)

        let targetY = panelY - 4
        let targetX = sceneWidth / 2

        let moveAction = SKAction.move(to: CGPoint(x: targetX, y: targetY), duration: 0.3)
        moveAction.timingMode = .easeIn
        let scaleAction = SKAction.scale(to: 1.0, duration: 0.3)
        let fadeAction = SKAction.fadeAlpha(to: 1.0, duration: 0.2)

        let group = SKAction.group([moveAction, scaleAction, fadeAction])
        flyingTile.run(group) {
            flyingTile.removeFromParent()
        }
    }

    // MARK: - Flash on Combination
    func flashCombinationEffect(color: UIColor) {
        let flashOverlay = SKShapeNode(rectOf: backdropPanel.frame.size, cornerRadius: 12)
        flashOverlay.fillColor = SpectrumPalette.skColor(color).withAlphaComponent(0.3)
        flashOverlay.strokeColor = SpectrumPalette.skColor(color).withAlphaComponent(0.8)
        flashOverlay.lineWidth = 2
        flashOverlay.position = backdropPanel.position
        flashOverlay.zPosition = 450
        addChild(flashOverlay)

        let fadeOut = SKAction.fadeAlpha(to: 0, duration: 0.4)
        flashOverlay.run(fadeOut) {
            flashOverlay.removeFromParent()
        }
    }

    // MARK: - Panel Height Accessor
    var displayPanelHeight: CGFloat {
        return panelHeight + 20
    }
}
