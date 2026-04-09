import SpriteKit

// MARK: - HUD Overlay for Game Scene
/// Displays score, coins, capacity, timer within the SpriteKit scene
final class ConstellationHudLayer: SKNode {

    // MARK: - Labels
    private let scoreValueLabel: SKLabelNode
    private let scoreTitleLabel: SKLabelNode
    private let coinageValueLabel: SKLabelNode
    private var coinIconLabel: SKLabelNode!
    private let capacityValueLabel: SKLabelNode
    private let capacityBarBackground: SKShapeNode
    private let capacityBarFill: SKShapeNode
    private let timerValueLabel: SKLabelNode
    private let timerTitleLabel: SKLabelNode
    private let comboIndicatorLabel: SKLabelNode

    // MARK: - Dimensions
    private let sceneWidth: CGFloat
    private let sceneHeight: CGFloat
    private let barMaxWidth: CGFloat

    // MARK: - Initialization
    init(sceneSize: CGSize) {
        self.sceneWidth = sceneSize.width
        self.sceneHeight = sceneSize.height
        self.barMaxWidth = sceneSize.width * 0.35

        let safeTop = sceneSize.height - ProportionAnchorKit.safeAreaMargins.top - 10
        let labelFontSize = ProportionAnchorKit.adaptiveFont(14)
        let valueFontSize = ProportionAnchorKit.adaptiveFont(20)

        // Score
        scoreTitleLabel = SKLabelNode(text: "SCORE")
        scoreTitleLabel.fontName = "Helvetica"
        scoreTitleLabel.fontSize = labelFontSize
        scoreTitleLabel.fontColor = SpectrumPalette.skColor(SpectrumPalette.fadedText)
        scoreTitleLabel.horizontalAlignmentMode = .left
        scoreTitleLabel.position = CGPoint(x: 16, y: safeTop - 5)

        scoreValueLabel = SKLabelNode(text: "0")
        scoreValueLabel.fontName = "Helvetica-Bold"
        scoreValueLabel.fontSize = valueFontSize
        scoreValueLabel.fontColor = .white
        scoreValueLabel.horizontalAlignmentMode = .left
        scoreValueLabel.position = CGPoint(x: 16, y: safeTop - 28)

        // Coins — offset left to avoid overlap with pause button
        let coinIconLabel = SKLabelNode(text: "$")
        coinIconLabel.fontName = "Helvetica-Bold"
        coinIconLabel.fontSize = valueFontSize
        coinIconLabel.fontColor = SpectrumPalette.skColor(SpectrumPalette.goldenEther)
        coinIconLabel.horizontalAlignmentMode = .right
        coinIconLabel.position = CGPoint(x: sceneSize.width - 60, y: safeTop - 5)
        self.coinIconLabel = coinIconLabel

        coinageValueLabel = SKLabelNode(text: "0")
        coinageValueLabel.fontName = "Helvetica-Bold"
        coinageValueLabel.fontSize = valueFontSize
        coinageValueLabel.fontColor = SpectrumPalette.skColor(SpectrumPalette.goldenEther)
        coinageValueLabel.horizontalAlignmentMode = .right
        coinageValueLabel.position = CGPoint(x: sceneSize.width - 60, y: safeTop - 28)

        // Capacity bar
        let barHeight: CGFloat = 8
        let barY = safeTop - 55

        capacityBarBackground = SKShapeNode(rectOf: CGSize(width: barMaxWidth, height: barHeight),
                                            cornerRadius: 4)
        capacityBarBackground.fillColor = SKColor.white.withAlphaComponent(0.15)
        capacityBarBackground.strokeColor = .clear
        capacityBarBackground.position = CGPoint(x: sceneSize.width / 2, y: barY)

        capacityBarFill = SKShapeNode(rectOf: CGSize(width: 1, height: barHeight - 2),
                                      cornerRadius: 3)
        capacityBarFill.fillColor = SpectrumPalette.skColor(SpectrumPalette.verdantPulse)
        capacityBarFill.strokeColor = .clear
        capacityBarFill.position = CGPoint(x: sceneSize.width / 2, y: barY)

        capacityValueLabel = SKLabelNode(text: "0/10")
        capacityValueLabel.fontName = "Helvetica-Bold"
        capacityValueLabel.fontSize = ProportionAnchorKit.adaptiveFont(12)
        capacityValueLabel.fontColor = .white
        capacityValueLabel.position = CGPoint(x: sceneSize.width / 2, y: barY + 10)

        // Timer
        timerTitleLabel = SKLabelNode(text: "TIME")
        timerTitleLabel.fontName = "Helvetica"
        timerTitleLabel.fontSize = labelFontSize
        timerTitleLabel.fontColor = SpectrumPalette.skColor(SpectrumPalette.fadedText)
        timerTitleLabel.horizontalAlignmentMode = .center
        timerTitleLabel.position = CGPoint(x: sceneSize.width / 2, y: safeTop - 5)

        timerValueLabel = SKLabelNode(text: "")
        timerValueLabel.fontName = "Helvetica-Bold"
        timerValueLabel.fontSize = valueFontSize
        timerValueLabel.fontColor = .white
        timerValueLabel.horizontalAlignmentMode = .center
        timerValueLabel.position = CGPoint(x: sceneSize.width / 2, y: safeTop - 28)

        // Combo indicator
        comboIndicatorLabel = SKLabelNode(text: "")
        comboIndicatorLabel.fontName = "Helvetica-Bold"
        comboIndicatorLabel.fontSize = ProportionAnchorKit.adaptiveFont(16)
        comboIndicatorLabel.fontColor = SpectrumPalette.skColor(SpectrumPalette.solarFlare)
        comboIndicatorLabel.horizontalAlignmentMode = .center
        comboIndicatorLabel.position = CGPoint(x: sceneSize.width / 2, y: barY - 20)

        super.init()

        self.zPosition = 500
        addChild(scoreTitleLabel)
        addChild(scoreValueLabel)
        addChild(coinIconLabel)
        addChild(coinageValueLabel)
        addChild(capacityBarBackground)
        addChild(capacityBarFill)
        addChild(capacityValueLabel)
        addChild(timerTitleLabel)
        addChild(timerValueLabel)
        addChild(comboIndicatorLabel)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) not implemented")
    }

    // MARK: - Update Methods
    func refreshScore(_ value: Int) {
        scoreValueLabel.text = "\(value)"
        // Pulse animation
        let scaleUp = SKAction.scale(to: 1.2, duration: 0.1)
        let scaleDown = SKAction.scale(to: 1.0, duration: 0.1)
        scoreValueLabel.run(SKAction.sequence([scaleUp, scaleDown]))
    }

    func refreshCoinage(_ value: Int) {
        coinageValueLabel.text = "\(value)"
        let scaleUp = SKAction.scale(to: 1.15, duration: 0.1)
        let scaleDown = SKAction.scale(to: 1.0, duration: 0.1)
        coinageValueLabel.run(SKAction.sequence([scaleUp, scaleDown]))
    }

    func refreshCapacity(current: Int, maximum: Int) {
        capacityValueLabel.text = "\(current)/\(maximum)"

        let fraction = CGFloat(current) / CGFloat(maximum)
        let fillWidth = max(barMaxWidth * fraction, 2)

        capacityBarFill.removeFromParent()

        let newFill = SKShapeNode(rectOf: CGSize(width: fillWidth, height: 6), cornerRadius: 3)
        newFill.fillColor = fraction >= 0.8 ?
            SpectrumPalette.skColor(SpectrumPalette.novaRose) :
            SpectrumPalette.skColor(SpectrumPalette.verdantPulse)
        newFill.strokeColor = .clear
        newFill.position = capacityBarBackground.position
        newFill.zPosition = capacityBarBackground.zPosition + 1

        addChild(newFill)

        // Warning flash when nearly full
        if fraction >= 0.8 {
            let flash = SKAction.sequence([
                SKAction.fadeAlpha(to: 0.5, duration: 0.2),
                SKAction.fadeAlpha(to: 1.0, duration: 0.2)
            ])
            newFill.run(flash)
        }
    }

    func refreshTimer(remaining: TimeInterval) {
        if remaining == .infinity {
            timerTitleLabel.isHidden = true
            timerValueLabel.isHidden = true
            return
        }
        timerTitleLabel.isHidden = false
        timerValueLabel.isHidden = false

        let seconds = Int(remaining)
        timerValueLabel.text = "\(seconds)s"

        if seconds <= 10 {
            timerValueLabel.fontColor = SpectrumPalette.skColor(SpectrumPalette.novaRose)
        } else {
            timerValueLabel.fontColor = .white
        }
    }

    func configureForVariant(_ variant: ArenaVariant) {
        if !variant.hasTimeConstraint {
            timerTitleLabel.isHidden = true
            timerValueLabel.isHidden = true
        }
    }
}
