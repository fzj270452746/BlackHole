import UIKit

// MARK: - Upgrade Panel
/// Modal for upgrading black hole radius and capacity
final class EscalationPanelOverlay {

    static func presentPanel(onDismiss: @escaping () -> Void) {
        let vault = PersistenceVaultAccess.shared

        let modal = ArcaneModalOverlay(title: "Upgrades")

        // Current coins
        modal.appendInfoRow(label: "Coins",
                            value: "\(vault.cumulativeCoinage)",
                            valueColor: SpectrumPalette.goldenEther)

        modal.appendDivider()

        // Radius upgrade
        let radiusTier = vault.radiusTierIndex
        let radiusCost = vault.radiusEscalationCost()
        let radiusMaxed = radiusTier >= PersistenceVaultAccess.maximumRadiusTier

        let radiusLabel = radiusMaxed ? "Radius (MAX)" : "Radius Lv.\(radiusTier + 1)"
        let radiusValue = radiusMaxed ? "Maxed" : "\(radiusCost) coins"
        modal.appendInfoRow(label: radiusLabel, value: radiusValue,
                            valueColor: radiusMaxed ? SpectrumPalette.verdantPulse : SpectrumPalette.accentText)
        modal.appendInfoRow(label: "Current Radius",
                            value: "\(Int(vault.currentRadiusValue))px")

        if !radiusMaxed {
            let canAfford = vault.cumulativeCoinage >= radiusCost
            modal.appendActionButton(title: "Upgrade Radius (\(radiusCost))",
                                      style: canAfford ? .success : .secondary) {
                if vault.withdrawCoinage(radiusCost) {
                    vault.radiusTierIndex += 1
                }
                onDismiss()
            }
        }

        modal.appendDivider()

        // Capacity upgrade
        let capacityTier = vault.capacityTierIndex
        let capacityCost = vault.capacityEscalationCost()
        let capacityMaxed = capacityTier >= PersistenceVaultAccess.maximumCapacityTier

        let capacityLabel = capacityMaxed ? "Capacity (MAX)" : "Capacity Lv.\(capacityTier + 1)"
        let capacityValue = capacityMaxed ? "Maxed" : "\(capacityCost) coins"
        modal.appendInfoRow(label: capacityLabel, value: capacityValue,
                            valueColor: capacityMaxed ? SpectrumPalette.verdantPulse : SpectrumPalette.accentText)
        modal.appendInfoRow(label: "Current Slots",
                            value: "\(vault.currentCapacityLimit)")

        if !capacityMaxed {
            let canAfford = vault.cumulativeCoinage >= capacityCost
            modal.appendActionButton(title: "Upgrade Capacity (\(capacityCost))",
                                      style: canAfford ? .success : .secondary) {
                if vault.withdrawCoinage(capacityCost) {
                    vault.capacityTierIndex += 1
                }
                onDismiss()
            }
        }

        modal.appendDivider()

        modal.appendActionButton(title: "Close", style: .secondary) {
            onDismiss()
        }

        modal.presentInWindow()
    }
}
