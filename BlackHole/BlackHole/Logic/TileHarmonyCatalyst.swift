import Foundation

// MARK: - Tile Combination Detection System
/// Automatically detects pairs, sequences, and triples from collected tiles
final class TileHarmonyCatalyst {

    // MARK: - Detection Result
    struct HarmonyDetection {
        let pattern: HarmonicPattern
        let involvedTiles: [PebbleIdentity]
    }

    private let arenaVariant: ArenaVariant

    init(variant: ArenaVariant) {
        self.arenaVariant = variant
    }

    // MARK: - Primary Detection
    /// Scans the hand for the highest-priority combination
    func detectOptimalHarmony(in hand: [PebbleIdentity]) -> HarmonyDetection? {
        // Priority: Triple > Sequence > Pair
        if arenaVariant.triplePermitted {
            if let triple = detectTriplet(in: hand) {
                return triple
            }
        }

        if arenaVariant.sequencePermitted {
            if let seq = detectSequence(in: hand) {
                return seq
            }
        }

        if let pair = detectCouplet(in: hand) {
            return pair
        }

        return nil
    }

    // MARK: - Check if a triplet can form with one more tile
    /// Returns the identity that could complete a pair into a triple
    func pendingTripletIdentity(in hand: [PebbleIdentity]) -> PebbleIdentity? {
        let countMap = buildFrequencyMap(hand)
        for (identity, count) in countMap where count == 2 {
            return identity
        }
        return nil
    }

    // MARK: - Pair Detection
    func detectCouplet(in hand: [PebbleIdentity]) -> HarmonyDetection? {
        let countMap = buildFrequencyMap(hand)

        for (identity, count) in countMap where count >= 2 {
            return HarmonyDetection(
                pattern: .couplet,
                involvedTiles: [identity, identity]
            )
        }
        return nil
    }

    // MARK: - Triple Detection
    func detectTriplet(in hand: [PebbleIdentity]) -> HarmonyDetection? {
        guard arenaVariant.triplePermitted else { return nil }

        let countMap = buildFrequencyMap(hand)

        for (identity, count) in countMap where count >= 3 {
            return HarmonyDetection(
                pattern: .triplet,
                involvedTiles: [identity, identity, identity]
            )
        }
        return nil
    }

    // MARK: - Sequence Detection
    func detectSequence(in hand: [PebbleIdentity]) -> HarmonyDetection? {
        guard arenaVariant.sequencePermitted else { return nil }

        // Group by suit
        for suit in PebbleSuitKind.allCases {
            let suitTiles = hand.filter { $0.suitKind == suit }
            let uniqueValues = Set(suitTiles.map { $0.faceValue }).sorted()

            // Look for 3 consecutive values
            for i in 0..<uniqueValues.count {
                let v = uniqueValues[i]
                if uniqueValues.contains(v + 1) && uniqueValues.contains(v + 2) {
                    return HarmonyDetection(
                        pattern: .sequence,
                        involvedTiles: [
                            PebbleIdentity(suitKind: suit, faceValue: v),
                            PebbleIdentity(suitKind: suit, faceValue: v + 1),
                            PebbleIdentity(suitKind: suit, faceValue: v + 2)
                        ]
                    )
                }
            }
        }
        return nil
    }

    // MARK: - Remove tiles from hand after combination
    func removeTilesFromHand(_ tilesToRemove: [PebbleIdentity], from hand: inout [PebbleIdentity]) {
        for tile in tilesToRemove {
            if let idx = hand.firstIndex(of: tile) {
                hand.remove(at: idx)
            }
        }
    }

    // MARK: - Helpers
    private func buildFrequencyMap(_ hand: [PebbleIdentity]) -> [PebbleIdentity: Int] {
        var map: [PebbleIdentity: Int] = [:]
        for tile in hand {
            map[tile, default: 0] += 1
        }
        return map
    }
}
