import SpriteKit

// MARK: - Tile Spawning System
/// Manages the creation and dropping of tiles from the top of the screen
final class PebbleRainOrchestrator {

    // MARK: - Properties
    private let sceneSize: CGSize
    private let tileSize: CGSize
    private var spawnInterval: TimeInterval = 0.8
    private var timeSinceLastSpawn: TimeInterval = 0
    private var difficultyAcceleration: TimeInterval = 0
    private var isActive: Bool = false

    // MARK: - Spawn Configuration
    private let horizontalPadding: CGFloat = 30
    private var spawnableWidth: CGFloat {
        return sceneSize.width - horizontalPadding * 2
    }

    // MARK: - Initialization
    init(sceneSize: CGSize, tileSize: CGSize) {
        self.sceneSize = sceneSize
        self.tileSize = tileSize
    }

    // MARK: - Control
    func activate() {
        isActive = true
        timeSinceLastSpawn = 0
    }

    func deactivate() {
        isActive = false
    }

    // MARK: - Update Loop
    func tickUpdate(deltaTime: TimeInterval) -> MahjongPebbleNode? {
        guard isActive else { return nil }

        timeSinceLastSpawn += deltaTime

        let adjustedInterval = max(spawnInterval - difficultyAcceleration, 0.35)
        guard timeSinceLastSpawn >= adjustedInterval else { return nil }

        timeSinceLastSpawn = 0
        return generatePebble()
    }

    func tickCoinChance() -> Bool {
        return Double.random(in: 0...1) < EtherealCoinageSpec.spawnProbability
    }

    // MARK: - Difficulty Progression
    func intensifyDifficulty(elapsed: TimeInterval) {
        // Gradually speed up spawning over time
        difficultyAcceleration = min(elapsed * 0.003, 0.4)
    }

    // MARK: - Pebble Generation
    private func generatePebble() -> MahjongPebbleNode {
        let identity = randomTileIdentity()
        let pebble = MahjongPebbleNode(identity: identity, dimension: tileSize)

        let xPos = CGFloat.random(in: horizontalPadding...(sceneSize.width - horizontalPadding))
        let yPos = sceneSize.height + tileSize.height

        pebble.position = CGPoint(x: xPos, y: yPos)
        pebble.zPosition = 20

        // Slight random rotation for variety
        pebble.zRotation = CGFloat.random(in: -0.2...0.2)

        return pebble
    }

    func generateCoin(dimension: CGFloat) -> EtherealCoinNode {
        let coin = EtherealCoinNode(dimension: dimension)

        let xPos = CGFloat.random(in: horizontalPadding...(sceneSize.width - horizontalPadding))
        let yPos = sceneSize.height + dimension

        coin.position = CGPoint(x: xPos, y: yPos)
        coin.zPosition = 22

        return coin
    }

    // MARK: - Random Tile
    private func randomTileIdentity() -> PebbleIdentity {
        let suit = PebbleSuitKind.allCases.randomElement()!
        let value = Int.random(in: 1...9)
        return PebbleIdentity(suitKind: suit, faceValue: value)
    }
}
