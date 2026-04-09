import UIKit

// MARK: - Game Over / Score Recap Modal
/// Displayed when a game session ends, showing stats and options
final class TallyRecapOverlay {

    static func presentRecap(chronicle: ChronicleKeeper, onReplay: @escaping () -> Void, onExit: @escaping () -> Void) {
        let variant = chronicle.arenaVariant
        let isNewBest = chronicle.accumulatedScore > 0 &&
            chronicle.accumulatedScore >= PersistenceVaultAccess.shared.pinnacleScore(for: variant)

        let title = isNewBest ? "New Best!" : "Game Over"
        let modal = ArcaneModalOverlay(title: title)

        // Score
        modal.appendInfoRow(label: "Score",
                            value: "\(chronicle.accumulatedScore)",
                            valueColor: SpectrumPalette.solarFlare)
        modal.appendInfoRow(label: "Best",
                            value: "\(PersistenceVaultAccess.shared.pinnacleScore(for: variant))",
                            valueColor: SpectrumPalette.accentText)

        modal.appendDivider()

        // Stats
        modal.appendInfoRow(label: "Tiles Absorbed",
                            value: "\(chronicle.tilesAbsorbed)")
        modal.appendInfoRow(label: "Pairs",
                            value: "\(chronicle.pairsFormed)",
                            valueColor: SpectrumPalette.pairFlash)
        if variant.sequencePermitted {
            modal.appendInfoRow(label: "Sequences",
                                value: "\(chronicle.sequencesFormed)",
                                valueColor: SpectrumPalette.sequenceFlash)
        }
        if variant.triplePermitted {
            modal.appendInfoRow(label: "Triples",
                                value: "\(chronicle.triplesFormed)",
                                valueColor: SpectrumPalette.tripleFlash)
        }

        modal.appendDivider()

        // Coins earned
        modal.appendInfoRow(label: "Coins Earned",
                            value: "+\(chronicle.sessionCoinage)",
                            valueColor: SpectrumPalette.goldenEther)

        // Buttons
        modal.appendActionButton(title: "Play Again", style: .primary) {
            onReplay()
        }
        modal.appendActionButton(title: "Main Menu", style: .secondary) {
            onExit()
        }

        modal.presentInWindow()
    }
}
