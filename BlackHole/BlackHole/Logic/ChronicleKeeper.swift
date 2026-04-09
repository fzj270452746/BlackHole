import Foundation

// MARK: - Score and Statistics Tracker
/// Manages scoring, combo tracking, and session statistics
final class ChronicleKeeper {

    // MARK: - Properties
    private(set) var accumulatedScore: Int = 0
    private(set) var sessionCoinage: Int = 0
    private(set) var consecutiveChains: Int = 0
    private(set) var pairsFormed: Int = 0
    private(set) var sequencesFormed: Int = 0
    private(set) var triplesFormed: Int = 0
    private(set) var tilesAbsorbed: Int = 0
    private(set) var coinsCollected: Int = 0
    private(set) var explosionTilesEliminated: Int = 0

    let arenaVariant: ArenaVariant

    // MARK: - Callbacks
    var onScoreChanged: ((Int) -> Void)?
    var onCoinageChanged: ((Int) -> Void)?

    init(variant: ArenaVariant) {
        self.arenaVariant = variant
    }

    // MARK: - Score Operations
    func registerCombination(pattern: HarmonicPattern) {
        let baseScore = pattern.scoreReward
        accumulatedScore += baseScore
        consecutiveChains += 1

        switch pattern {
        case .couplet: pairsFormed += 1
        case .sequence: sequencesFormed += 1
        case .triplet: triplesFormed += 1
        }

        onScoreChanged?(accumulatedScore)
    }

    func registerExplosionBonus(tileCount: Int) {
        let bonus = tileCount * 5
        accumulatedScore += bonus
        explosionTilesEliminated += tileCount
        onScoreChanged?(accumulatedScore)
    }

    func registerTileAbsorbed() {
        tilesAbsorbed += 1
    }

    func registerCoinCollected() {
        let amount = EtherealCoinageSpec.coinReward
        sessionCoinage += amount
        coinsCollected += 1
        onCoinageChanged?(sessionCoinage)
    }

    func resetChainCounter() {
        consecutiveChains = 0
    }

    // MARK: - Session End
    func finalizeSession() {
        PersistenceVaultAccess.shared.depositCoinage(sessionCoinage)
        PersistenceVaultAccess.shared.updatePinnacle(for: arenaVariant, score: accumulatedScore)
        PersistenceVaultAccess.shared.incrementSessionCount()
    }
}
