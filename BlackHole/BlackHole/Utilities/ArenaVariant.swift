import Foundation

// MARK: - Game Mode Enumeration
/// Defines the different gameplay variants available
enum ArenaVariant: Int, CaseIterable {
    case classicEndurance = 0   // Classic: no timer, play for high score
    case chronoPressure = 1     // Timed: 60 second sprint
    case constraintTrial = 2    // Challenge: pairs only, no sequences or triples

    var displayTitle: String {
        switch self {
        case .classicEndurance: return "Classic"
        case .chronoPressure: return "Time Rush"
        case .constraintTrial: return "Challenge"
        }
    }

    var briefDescription: String {
        switch self {
        case .classicEndurance: return "No time limit\nChase the highest score"
        case .chronoPressure: return "60 seconds\nScore as much as you can"
        case .constraintTrial: return "Pairs only\nNo sequences or triples"
        }
    }

    var iconSymbol: String {
        switch self {
        case .classicEndurance: return "infinity"
        case .chronoPressure: return "timer"
        case .constraintTrial: return "bolt.shield"
        }
    }

    var hasTimeConstraint: Bool {
        return self == .chronoPressure
    }

    var sessionDuration: TimeInterval {
        switch self {
        case .classicEndurance: return .infinity
        case .chronoPressure: return 60
        case .constraintTrial: return .infinity
        }
    }

    var sequencePermitted: Bool {
        return self != .constraintTrial
    }

    var triplePermitted: Bool {
        return self != .constraintTrial
    }
}

// MARK: - Tile Suit Definition
enum PebbleSuitKind: Int, CaseIterable {
    case wan = 0    // 万子
    case tiao = 1   // 条子
    case tong = 2   // 筒子

    var assetPrefix: String {
        switch self {
        case .wan: return "tile_wan_"
        case .tiao: return "tile_tiao_"
        case .tong: return "tile_tong_"
        }
    }

    var displayName: String {
        switch self {
        case .wan: return "Wan"
        case .tiao: return "Tiao"
        case .tong: return "Tong"
        }
    }
}

// MARK: - Tile Identity
struct PebbleIdentity: Equatable, Hashable {
    let suitKind: PebbleSuitKind
    let faceValue: Int // 1-9

    var assetName: String {
        return "\(suitKind.assetPrefix)\(faceValue)"
    }

    var sortingIndex: Int {
        return suitKind.rawValue * 10 + faceValue
    }

    static func == (lhs: PebbleIdentity, rhs: PebbleIdentity) -> Bool {
        return lhs.suitKind == rhs.suitKind && lhs.faceValue == rhs.faceValue
    }
}

// MARK: - Combination Types
enum HarmonicPattern {
    case couplet       // Pair: 2 identical tiles
    case sequence      // Sequence: 3 consecutive same suit
    case triplet       // Triple: 3 identical tiles

    var scoreReward: Int {
        switch self {
        case .couplet: return 10
        case .sequence: return 20
        case .triplet: return 40
        }
    }

    var explosionBonusPerTile: Int {
        return 5
    }

    var displayLabel: String {
        switch self {
        case .couplet: return "Pair!"
        case .sequence: return "Sequence!"
        case .triplet: return "Triple!"
        }
    }
}

// MARK: - Coin Parameters
struct EtherealCoinageSpec {
    static let coinReward: Int = 3
    static let coinAssetName: String = "item_coin"
    static let spawnProbability: Double = 0.03
}
