import Foundation

// MARK: - Persistent Data Storage Manager
/// Handles saving/loading game progress, upgrades, and settings
final class PersistenceVaultAccess {

    static let shared = PersistenceVaultAccess()

    private let storageVault = UserDefaults.standard

    // MARK: - Storage Keys
    private enum VaultKey: String {
        case cumulativeCoinage = "vault_cumulative_coinage"
        case radiusTierIndex = "vault_radius_tier_index"
        case capacityTierIndex = "vault_capacity_tier_index"
        case pinnacleClassicScore = "vault_pinnacle_classic"
        case pinnacleTimedScore = "vault_pinnacle_timed"
        case pinnacleChallengeScore = "vault_pinnacle_challenge"
        case acousticEnabled = "vault_acoustic_enabled"
        case melodicEnabled = "vault_melodic_enabled"
        case hapticFeedbackEnabled = "vault_haptic_enabled"
        case totalSessionsPlayed = "vault_total_sessions"
    }

    private init() {}

    // MARK: - Coinage
    var cumulativeCoinage: Int {
        get { storageVault.integer(forKey: VaultKey.cumulativeCoinage.rawValue) }
        set { storageVault.set(newValue, forKey: VaultKey.cumulativeCoinage.rawValue) }
    }

    func depositCoinage(_ amount: Int) {
        cumulativeCoinage += amount
    }

    func withdrawCoinage(_ amount: Int) -> Bool {
        guard cumulativeCoinage >= amount else { return false }
        cumulativeCoinage -= amount
        return true
    }

    // MARK: - Upgrade Tiers
    var radiusTierIndex: Int {
        get { storageVault.integer(forKey: VaultKey.radiusTierIndex.rawValue) }
        set { storageVault.set(newValue, forKey: VaultKey.radiusTierIndex.rawValue) }
    }

    var capacityTierIndex: Int {
        get { storageVault.integer(forKey: VaultKey.capacityTierIndex.rawValue) }
        set { storageVault.set(newValue, forKey: VaultKey.capacityTierIndex.rawValue) }
    }

    // MARK: - Derived Game Parameters
    var currentRadiusValue: CGFloat {
        let baseMagnitude: CGFloat = 80
        let tierBonus: CGFloat = CGFloat(radiusTierIndex) * 10
        return baseMagnitude + tierBonus
    }

    var currentCapacityLimit: Int {
        let baseSlots = 10
        let tierBonus = capacityTierIndex
        return baseSlots + tierBonus
    }

    // MARK: - Upgrade Cost Calculations
    func radiusEscalationCost() -> Int {
        let baseCost = 120
        return baseCost + radiusTierIndex * 60
    }

    func capacityEscalationCost() -> Int {
        let baseCost = 150
        return baseCost + capacityTierIndex * 70
    }

    static let maximumRadiusTier = 10
    static let maximumCapacityTier = 10

    // MARK: - Pinnacle Scores
    func pinnacleScore(for variant: ArenaVariant) -> Int {
        switch variant {
        case .classicEndurance:
            return storageVault.integer(forKey: VaultKey.pinnacleClassicScore.rawValue)
        case .chronoPressure:
            return storageVault.integer(forKey: VaultKey.pinnacleTimedScore.rawValue)
        case .constraintTrial:
            return storageVault.integer(forKey: VaultKey.pinnacleChallengeScore.rawValue)
        }
    }

    func updatePinnacle(for variant: ArenaVariant, score: Int) {
        let current = pinnacleScore(for: variant)
        guard score > current else { return }
        switch variant {
        case .classicEndurance:
            storageVault.set(score, forKey: VaultKey.pinnacleClassicScore.rawValue)
        case .chronoPressure:
            storageVault.set(score, forKey: VaultKey.pinnacleTimedScore.rawValue)
        case .constraintTrial:
            storageVault.set(score, forKey: VaultKey.pinnacleChallengeScore.rawValue)
        }
    }

    // MARK: - Settings
    var acousticEnabled: Bool {
        get {
            if storageVault.object(forKey: VaultKey.acousticEnabled.rawValue) == nil { return true }
            return storageVault.bool(forKey: VaultKey.acousticEnabled.rawValue)
        }
        set { storageVault.set(newValue, forKey: VaultKey.acousticEnabled.rawValue) }
    }

    var melodicEnabled: Bool {
        get {
            if storageVault.object(forKey: VaultKey.melodicEnabled.rawValue) == nil { return true }
            return storageVault.bool(forKey: VaultKey.melodicEnabled.rawValue)
        }
        set { storageVault.set(newValue, forKey: VaultKey.melodicEnabled.rawValue) }
    }

    var hapticFeedbackEnabled: Bool {
        get {
            if storageVault.object(forKey: VaultKey.hapticFeedbackEnabled.rawValue) == nil { return true }
            return storageVault.bool(forKey: VaultKey.hapticFeedbackEnabled.rawValue)
        }
        set { storageVault.set(newValue, forKey: VaultKey.hapticFeedbackEnabled.rawValue) }
    }

    // MARK: - Session Tracking
    var totalSessionsPlayed: Int {
        get { storageVault.integer(forKey: VaultKey.totalSessionsPlayed.rawValue) }
        set { storageVault.set(newValue, forKey: VaultKey.totalSessionsPlayed.rawValue) }
    }

    func incrementSessionCount() {
        totalSessionsPlayed += 1
    }
}
