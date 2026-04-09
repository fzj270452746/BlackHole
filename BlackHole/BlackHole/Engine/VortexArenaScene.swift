import SpriteKit

// MARK: - Main Game Scene
/// The primary SpriteKit scene managing all gameplay
final class VortexArenaScene: SKScene, SKPhysicsContactDelegate {

    // MARK: - Game Objects
    private var singularity: SingularitySprite!
    private var hudLayer: ConstellationHudLayer!
    private var handDisplay: CelestialHandDisplay!

    // MARK: - Game Systems
    private var harmonyCatalyst: TileHarmonyCatalyst!
    private var chronicle: ChronicleKeeper!
    private var pebbleOrchestrator: PebbleRainOrchestrator!

    // MARK: - Game State
    private var collectedHand: [PebbleIdentity] = []
    private var activePebbles: [MahjongPebbleNode] = []
    private var activeCoins: [EtherealCoinNode] = []
    private var arenaVariant: ArenaVariant = .classicEndurance
    private var isSessionActive: Bool = false
    private var elapsedDuration: TimeInterval = 0
    private var remainingDuration: TimeInterval = 0
    private var lastUpdateTimestamp: TimeInterval = 0

    // MARK: - Pair-to-Triple Wait
    private var pendingPairIdentity: PebbleIdentity?
    private var pairWaitTimer: TimeInterval = 0
    private let pairToTripleGracePeriod: TimeInterval = 1.0

    // MARK: - Touch Tracking
    private var touchOriginOffset: CGPoint = .zero

    // MARK: - Callbacks
    var onSessionConcluded: ((ChronicleKeeper) -> Void)?
    var onPauseRequested: (() -> Void)?

    // MARK: - Configuration
    func configureArena(variant: ArenaVariant) {
        self.arenaVariant = variant
    }

    // MARK: - Scene Lifecycle
    override func didMove(to view: SKView) {
        super.didMove(to: view)
        backgroundColor = .clear

        setupPhysicsWorld()
        setupBackground()
        setupBoundaries()
        setupSingularity()
        setupHud()
        setupPauseButton()
        initializeSystems()
        beginSession()
    }

    // MARK: - Setup Methods
    private func setupPhysicsWorld() {
        physicsWorld.gravity = CGVector(dx: 0, dy: -4.0)
        physicsWorld.contactDelegate = self
    }

    private func setupBackground() {
        let bgTexture = SKTexture(imageNamed: "bg_game_main")
        let bgNode = SKSpriteNode(texture: bgTexture, size: self.size)
        bgNode.position = CGPoint(x: size.width / 2, y: size.height / 2)
        bgNode.zPosition = -10
        addChild(bgNode)

        // Dark overlay for better contrast
        let overlay = SKSpriteNode(color: SKColor.black.withAlphaComponent(0.3), size: self.size)
        overlay.position = CGPoint(x: size.width / 2, y: size.height / 2)
        overlay.zPosition = -9
        addChild(overlay)
    }

    private func setupBoundaries() {
        // Floor — raised to clear hand display panel
        let floorY: CGFloat = 100
        let floorBody = SKPhysicsBody(edgeFrom: CGPoint(x: 0, y: floorY),
                                       to: CGPoint(x: size.width, y: floorY))
        floorBody.categoryBitMask = PhysicsStratum.boundary
        floorBody.friction = 0.3
        let floorNode = SKNode()
        floorNode.physicsBody = floorBody
        floorNode.position = .zero
        addChild(floorNode)

        // Left wall
        let leftWall = SKPhysicsBody(edgeFrom: CGPoint(x: 0, y: 0),
                                      to: CGPoint(x: 0, y: size.height))
        leftWall.categoryBitMask = PhysicsStratum.boundary
        let leftNode = SKNode()
        leftNode.physicsBody = leftWall
        addChild(leftNode)

        // Right wall
        let rightWall = SKPhysicsBody(edgeFrom: CGPoint(x: size.width, y: 0),
                                       to: CGPoint(x: size.width, y: size.height))
        rightWall.categoryBitMask = PhysicsStratum.boundary
        let rightNode = SKNode()
        rightNode.physicsBody = rightWall
        addChild(rightNode)
    }

    private func setupSingularity() {
        let radius = PersistenceVaultAccess.shared.currentRadiusValue
        singularity = SingularitySprite(radius: radius * ProportionAnchorKit.uniformScale)
        singularity.position = CGPoint(x: size.width / 2, y: size.height * 0.35)
        singularity.zPosition = 50
        addChild(singularity)
    }

    private func setupHud() {
        hudLayer = ConstellationHudLayer(sceneSize: size)
        hudLayer.configureForVariant(arenaVariant)
        addChild(hudLayer)

        handDisplay = CelestialHandDisplay(sceneSize: size)
        addChild(handDisplay)
    }

    private func setupPauseButton() {
        let pauseSize = ProportionAnchorKit.adaptiveUnit(36)
        let pauseButton = SKShapeNode(rectOf: CGSize(width: pauseSize, height: pauseSize),
                                       cornerRadius: 8)
        pauseButton.fillColor = SKColor.white.withAlphaComponent(0.15)
        pauseButton.strokeColor = SKColor.white.withAlphaComponent(0.3)
        pauseButton.lineWidth = 1
        pauseButton.position = CGPoint(x: size.width - 30,
                                        y: size.height - ProportionAnchorKit.safeAreaMargins.top - 20)
        pauseButton.zPosition = 600
        pauseButton.name = "pauseTrigger"
        addChild(pauseButton)

        // Pause icon (two vertical bars)
        let barWidth: CGFloat = 3
        let barHeight: CGFloat = pauseSize * 0.4
        let barSpacing: CGFloat = 5

        let leftBar = SKShapeNode(rectOf: CGSize(width: barWidth, height: barHeight))
        leftBar.fillColor = .white
        leftBar.strokeColor = .clear
        leftBar.position = CGPoint(x: -barSpacing, y: 0)
        pauseButton.addChild(leftBar)

        let rightBar = SKShapeNode(rectOf: CGSize(width: barWidth, height: barHeight))
        rightBar.fillColor = .white
        rightBar.strokeColor = .clear
        rightBar.position = CGPoint(x: barSpacing, y: 0)
        pauseButton.addChild(rightBar)
    }

    private func initializeSystems() {
        harmonyCatalyst = TileHarmonyCatalyst(variant: arenaVariant)
        chronicle = ChronicleKeeper(variant: arenaVariant)

        let tileSize = ProportionAnchorKit.pebbleDimension()
        pebbleOrchestrator = PebbleRainOrchestrator(sceneSize: size, tileSize: tileSize)

        // Bind HUD updates
        chronicle.onScoreChanged = { [weak self] score in
            self?.hudLayer.refreshScore(score)
        }
        chronicle.onCoinageChanged = { [weak self] coins in
            self?.hudLayer.refreshCoinage(coins)
        }
    }

    private func beginSession() {
        isSessionActive = true
        elapsedDuration = 0
        remainingDuration = arenaVariant.sessionDuration
        collectedHand = []
        lastUpdateTimestamp = 0

        pebbleOrchestrator.activate()

        let capacity = PersistenceVaultAccess.shared.currentCapacityLimit
        hudLayer.refreshCapacity(current: 0, maximum: capacity)
        hudLayer.refreshScore(0)
        hudLayer.refreshCoinage(0)

        if arenaVariant.hasTimeConstraint {
            hudLayer.refreshTimer(remaining: remainingDuration)
        }
    }

    // MARK: - Game Loop
    override func update(_ currentTime: TimeInterval) {
        guard isSessionActive else { return }

        // Calculate delta
        if lastUpdateTimestamp == 0 {
            lastUpdateTimestamp = currentTime
        }
        let deltaTime = currentTime - lastUpdateTimestamp
        lastUpdateTimestamp = currentTime

        // Ignore very large delta (e.g., app backgrounded)
        guard deltaTime < 1.0 else { return }

        elapsedDuration += deltaTime

        // Timer
        if arenaVariant.hasTimeConstraint {
            remainingDuration -= deltaTime
            hudLayer.refreshTimer(remaining: remainingDuration)

            if remainingDuration <= 0 {
                concludeSession()
                return
            }
        }

        // Difficulty progression
        pebbleOrchestrator.intensifyDifficulty(elapsed: elapsedDuration)

        // Spawn tiles
        if let newPebble = pebbleOrchestrator.tickUpdate(deltaTime: deltaTime) {
            addChild(newPebble)
            activePebbles.append(newPebble)
        }

        // Spawn coins occasionally
        if pebbleOrchestrator.tickCoinChance() {
            let coinDimension = ProportionAnchorKit.adaptiveUnit(30)
            let coin = pebbleOrchestrator.generateCoin(dimension: coinDimension)
            addChild(coin)
            activeCoins.append(coin)
        }

        // Check proximity absorption
        performProximityAbsorption()

        // Pair-to-triple grace period
        if pendingPairIdentity != nil {
            pairWaitTimer += deltaTime
            if pairWaitTimer >= pairToTripleGracePeriod {
                executePendingPairCombo()
            }
        }

        // Clean up off-screen pebbles
        cleanupOffScreenNodes()
    }

    // MARK: - Proximity Absorption
    private func performProximityAbsorption() {
        let absorptionRange = singularity.absorptionRadius
        let center = singularity.position
        let capacityLimit = PersistenceVaultAccess.shared.currentCapacityLimit

        for pebble in activePebbles where !pebble.isBeingAbsorbed && !pebble.hasBeenConsumed {
            let distance = hypot(pebble.position.x - center.x,
                                pebble.position.y - center.y)

            if distance < absorptionRange {
                // Check capacity
                if collectedHand.count >= capacityLimit {
                    singularity.displayOverloadWarning()
                    CelestialEffectsForge.spawnCapacityWarning(in: self)
                    concludeSession()
                    return
                }

                absorbPebble(pebble)
            } else if distance < absorptionRange * 1.5 {
                // Gravitational pull effect
                let pullStrength: CGFloat = 150 / max(distance, 1)
                let dx = (center.x - pebble.position.x) * pullStrength * 0.02
                let dy = (center.y - pebble.position.y) * pullStrength * 0.02
                pebble.physicsBody?.applyForce(CGVector(dx: dx, dy: dy))
            }
        }

        // Coin absorption
        for coin in activeCoins where !coin.hasBeenCollected {
            let distance = hypot(coin.position.x - center.x,
                                coin.position.y - center.y)

            if distance < absorptionRange {
                collectCoin(coin)
            }
        }
    }

    // MARK: - Absorb Tile
    private func absorbPebble(_ pebble: MahjongPebbleNode) {
        let pebblePosition = pebble.position
        pebble.initiateAbsorption(toward: singularity.position) { [weak self] in
            guard let self = self else { return }

            pebble.removeFromParent()
            self.activePebbles.removeAll { $0 === pebble }

            // Add to hand
            self.collectedHand.append(pebble.pebbleIdentity)
            self.chronicle.registerTileAbsorbed()

            // Update HUD
            let capacity = PersistenceVaultAccess.shared.currentCapacityLimit
            self.hudLayer.refreshCapacity(current: self.collectedHand.count, maximum: capacity)

            // Update hand display
            self.handDisplay.animateNewTileEntry(identity: pebble.pebbleIdentity, fromPosition: pebblePosition)
            self.handDisplay.refreshHand(self.collectedHand)

            self.singularity.flashOnAbsorption()

            // Check for combinations
            self.evaluateHandCombinations(newTile: pebble.pebbleIdentity)

            // Haptic feedback
            if PersistenceVaultAccess.shared.hapticFeedbackEnabled {
                let feedback = UIImpactFeedbackGenerator(style: .light)
                feedback.impactOccurred()
            }
        }
    }

    // MARK: - Collect Coin
    private func collectCoin(_ coin: EtherealCoinNode) {
        coin.collectWithEffect { [weak self] in
            guard let self = self else { return }
            coin.removeFromParent()
            self.activeCoins.removeAll { $0 === coin }

            self.chronicle.registerCoinCollected()
            CelestialEffectsForge.spawnCoinCollectionBurst(at: coin.position, in: self)
            CelestialEffectsForge.spawnScorePopup("+\(EtherealCoinageSpec.coinReward)",
                                                   color: SpectrumPalette.goldenEther,
                                                   at: coin.position, in: self)

            if PersistenceVaultAccess.shared.hapticFeedbackEnabled {
                let feedback = UIImpactFeedbackGenerator(style: .medium)
                feedback.impactOccurred()
            }
        }
    }

    // MARK: - Combination Evaluation
    private func evaluateHandCombinations(newTile: PebbleIdentity) {
        // Check for triple first
        if let tripleDetection = harmonyCatalyst.detectTriplet(in: collectedHand) {
            // If we were waiting for a pair to become triple, cancel the wait
            pendingPairIdentity = nil
            pairWaitTimer = 0
            executeCombination(tripleDetection)
            return
        }

        // Check if a pair exists and might become a triple
        if let pendingIdentity = harmonyCatalyst.pendingTripletIdentity(in: collectedHand) {
            if pendingPairIdentity == nil {
                // Start grace period for pair
                pendingPairIdentity = pendingIdentity
                pairWaitTimer = 0
                return
            } else if pendingIdentity == pendingPairIdentity {
                // Still waiting for same potential triple
                return
            }
        }

        // Check for sequence — sequence outranks pair, so execute even if pair is pending
        if let seqDetection = harmonyCatalyst.detectSequence(in: collectedHand) {
            pendingPairIdentity = nil
            pairWaitTimer = 0
            executeCombination(seqDetection)
            return
        }

        // If we have a pending pair and new tile doesn't help form triple
        if pendingPairIdentity != nil && newTile != pendingPairIdentity {
            // Don't immediately resolve - let the timer handle it
        }
    }

    private func executePendingPairCombo() {
        guard let identity = pendingPairIdentity else { return }
        pendingPairIdentity = nil
        pairWaitTimer = 0

        // Check one more time for triple
        if let tripleDetection = harmonyCatalyst.detectTriplet(in: collectedHand) {
            executeCombination(tripleDetection)
            return
        }

        // Check for sequence before falling back to pair
        if let seqDetection = harmonyCatalyst.detectSequence(in: collectedHand) {
            executeCombination(seqDetection)
            return
        }

        // Execute pair
        let pairDetection = TileHarmonyCatalyst.HarmonyDetection(
            pattern: .couplet,
            involvedTiles: [identity, identity]
        )
        executeCombination(pairDetection)
    }

    private func executeCombination(_ detection: TileHarmonyCatalyst.HarmonyDetection) {
        // Remove tiles from hand
        harmonyCatalyst.removeTilesFromHand(detection.involvedTiles, from: &collectedHand)

        // Update capacity display
        let capacity = PersistenceVaultAccess.shared.currentCapacityLimit
        hudLayer.refreshCapacity(current: collectedHand.count, maximum: capacity)

        // Register score
        chronicle.registerCombination(pattern: detection.pattern)

        // Show combo label
        let comboColor: UIColor
        switch detection.pattern {
        case .couplet: comboColor = SpectrumPalette.pairFlash
        case .sequence: comboColor = SpectrumPalette.sequenceFlash
        case .triplet: comboColor = SpectrumPalette.tripleFlash
        }

        CelestialEffectsForge.spawnComboLabel(detection.pattern.displayLabel,
                                               color: comboColor, in: self)

        // Flash hand display and refresh
        handDisplay.flashCombinationEffect(color: comboColor)
        handDisplay.refreshHand(collectedHand)

        // Execute explosion
        executeExplosion(for: detection.pattern)

        // Haptic
        if PersistenceVaultAccess.shared.hapticFeedbackEnabled {
            let feedback = UIImpactFeedbackGenerator(style: .heavy)
            feedback.impactOccurred()
        }
    }

    // MARK: - Explosion Execution
    private func executeExplosion(for pattern: HarmonicPattern) {
        let center = singularity.position

        switch pattern {
        case .couplet:
            // Small explosion - nearby tiles
            let blastRadius = singularity.absorptionRadius * 1.5
            CelestialEffectsForge.spawnSmallDetonation(at: center, in: self)
            eliminateNearbyPebbles(center: center, radius: blastRadius)

        case .sequence:
            // Large explosion
            let blastRadius = singularity.absorptionRadius * 3.0
            CelestialEffectsForge.spawnLargeDetonation(at: center, in: self)
            eliminateNearbyPebbles(center: center, radius: blastRadius)

        case .triplet:
            // Full screen explosion
            CelestialEffectsForge.spawnFullScreenDetonation(in: self)
            eliminateAllPebbles()
        }
    }

    private func eliminateNearbyPebbles(center: CGPoint, radius: CGFloat) {
        var eliminatedCount = 0

        let pebblesToEliminate = activePebbles.filter { pebble in
            !pebble.isBeingAbsorbed && !pebble.hasBeenConsumed &&
            hypot(pebble.position.x - center.x, pebble.position.y - center.y) <= radius
        }

        for pebble in pebblesToEliminate {
            eliminatedCount += 1
            let flashColor: UIColor = SpectrumPalette.solarFlare

            pebble.detonateWithFlash(flashColor: flashColor) { [weak self] in
                let pos = pebble.position
                pebble.removeFromParent()
                self?.activePebbles.removeAll { $0 === pebble }

                CelestialEffectsForge.spawnScorePopup("+5",
                    color: SpectrumPalette.solarFlare, at: pos, in: self!)
            }
        }

        if eliminatedCount > 0 {
            chronicle.registerExplosionBonus(tileCount: eliminatedCount)
        }
    }

    private func eliminateAllPebbles() {
        var eliminatedCount = 0

        let allPebbles = activePebbles.filter { !$0.isBeingAbsorbed && !$0.hasBeenConsumed }

        for (index, pebble) in allPebbles.enumerated() {
            eliminatedCount += 1

            let delay = SKAction.wait(forDuration: Double(index) * 0.03)
            pebble.run(delay) { [weak self] in
                guard let self = self else { return }
                pebble.detonateWithFlash(flashColor: SpectrumPalette.tripleFlash) {
                    pebble.removeFromParent()
                    self.activePebbles.removeAll { $0 === pebble }
                }
            }
        }

        if eliminatedCount > 0 {
            chronicle.registerExplosionBonus(tileCount: eliminatedCount)
        }
    }

    // MARK: - Cleanup
    private func cleanupOffScreenNodes() {
        let threshold: CGFloat = -100

        activePebbles.removeAll { pebble in
            if pebble.position.y < threshold {
                pebble.removeFromParent()
                return true
            }
            return false
        }

        activeCoins.removeAll { coin in
            if coin.position.y < threshold {
                coin.removeFromParent()
                return true
            }
            return false
        }
    }

    // MARK: - Session End
    private func concludeSession() {
        guard isSessionActive else { return }
        isSessionActive = false

        pebbleOrchestrator.deactivate()
        chronicle.finalizeSession()

        // Dramatic pause before callback
        let wait = SKAction.wait(forDuration: 0.8)
        run(wait) { [weak self] in
            guard let self = self else { return }
            self.onSessionConcluded?(self.chronicle)
        }
    }

    // MARK: - Touch Handling
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)

        // Check pause button
        let touchedNodes = nodes(at: location)
        for node in touchedNodes {
            if node.name == "pauseTrigger" || node.parent?.name == "pauseTrigger" {
                onPauseRequested?()
                return
            }
        }

        // Start dragging singularity
        touchOriginOffset = CGPoint(
            x: singularity.position.x - location.x,
            y: singularity.position.y - location.y
        )
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first, isSessionActive else { return }
        let location = touch.location(in: self)

        // Clamp within boundaries
        let newX = min(max(location.x + touchOriginOffset.x, 30), size.width - 30)
        let newY = min(max(location.y + touchOriginOffset.y, 80), size.height - 80)

        singularity.relocateTo(CGPoint(x: newX, y: newY))
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        // No special action needed
    }

    // MARK: - Physics Contact
    func didBegin(_ contact: SKPhysicsContact) {
        // Contact handling is done via proximity in update loop
        // This delegate is kept for potential future use
    }
}
