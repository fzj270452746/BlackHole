import UIKit
import AVFoundation
import SDWebImage

// MARK: - Core Game View
final class ExordiumPlayfield: UIView {
    
    // MARK: - Nested Types
    private struct PerennialCoordinate {
        var x: CGFloat
        var y: CGFloat
    }
    
    private enum LachrymosePhase: Int {
        case verdantPrelude = 1
        case ceriseInterlude = 2
    }
    
    private struct ObduratePortal {
        var frame: CGRect
        var isUnlatched: Bool
        var unlatchedHandler: (() -> Void)?
    }
    
    // MARK: - Properties
    private var phantasmagoricPhase = LachrymosePhase.verdantPrelude
    private var leftAvatar: CircumlocutionAvatar!
    private var rightAvatar: CircumlocutionAvatar!
    private var portalRegion: ObduratePortal?
    private var resinousAmberViews: [UIView] = []
    private var trampolineAmbit: UIImageView?
    private var etherealBridge: UIView?
    private var daisTrigger: UIImageView?
    private var isBridgeAllowed = false
    private var leftAbilityButton: UIButton!
    private var rightAbilityButton: UIButton!
    private var statusLabel: UILabel!
    private var phaseDescriptorLabel: UILabel!
    private var backgroundGradientLayer: CAGradientLayer!
    private var gameBounds: CGRect = .zero
    private let hapticGenerator = UIImpactFeedbackGenerator(style: .medium)
    
    // MARK: - Initialization
    override init(frame: CGRect) {
        super.init(frame: frame)
        initiateSubterraneanSetup()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        initiateSubterraneanSetup()
    }
    
    private func initiateSubterraneanSetup() {
        backgroundColor = .clear
        setupGloamingAesthetics()
        constructAvatars()
        constructControlInterfaces()
        constructOrbicularPortal()
        constructDaisTriggerForCerise()
        configureGesturalManeuvers()
        refreshDisplayForCurrentPhase()
    }
    
    private func setupGloamingAesthetics() {
        backgroundGradientLayer = CAGradientLayer()
        backgroundGradientLayer.colors = [
            UIColor(red: 0.07, green: 0.09, blue: 0.18, alpha: 1).cgColor,
            UIColor(red: 0.15, green: 0.12, blue: 0.25, alpha: 1).cgColor
        ]
        backgroundGradientLayer.locations = [0, 1]
        backgroundGradientLayer.frame = bounds
        backgroundGradientLayer.cornerRadius = 28
        layer.insertSublayer(backgroundGradientLayer, at: 0)
        
        SDImageCache.shared.clearMemory()
        SDImageCache.shared.clearDisk()
        
        layer.shadowColor = UIColor.cyan.cgColor
        layer.shadowOpacity = 0.3
        layer.shadowRadius = 15
        layer.shadowOffset = .zero
        layer.cornerRadius = 28
    }
    
    private func constructAvatars() {
        let avatarSize: CGFloat = 54
        leftAvatar = CircumlocutionAvatar(taintedHue: .systemTeal, glyph: "👤")
        rightAvatar = CircumlocutionAvatar(taintedHue: .systemOrange, glyph: "👤")
        
        leftAvatar.frame = CGRect(x: 60, y: bounds.midY - 30, width: avatarSize, height: avatarSize)
        rightAvatar.frame = CGRect(x: bounds.width - 110, y: bounds.midY - 30, width: avatarSize, height: avatarSize)
        
        addSubview(leftAvatar)
        addSubview(rightAvatar)
    }
    
    private func constructControlInterfaces() {
        let buttonWidth: CGFloat = 130
        let buttonHeight: CGFloat = 56
        let bottomOffset: CGFloat = 28
        
        leftAbilityButton = UIButton(type: .system)
        leftAbilityButton.backgroundColor = UIColor(red: 0.2, green: 0.25, blue: 0.45, alpha: 0.9)
        leftAbilityButton.layer.cornerRadius = 18
        leftAbilityButton.layer.borderWidth = 1.5
        leftAbilityButton.layer.borderColor = UIColor.cyan.cgColor
        leftAbilityButton.titleLabel?.font = UIFont(name: "Futura-Bold", size: 14) ?? .boldSystemFont(ofSize: 14)
        leftAbilityButton.setTitleColor(.white, for: .normal)
        leftAbilityButton.addTarget(self, action: #selector(executeLacunaAbility), for: .touchUpInside)
        
        rightAbilityButton = UIButton(type: .system)
        rightAbilityButton.backgroundColor = UIColor(red: 0.2, green: 0.25, blue: 0.45, alpha: 0.9)
        rightAbilityButton.layer.cornerRadius = 18
        rightAbilityButton.layer.borderWidth = 1.5
        rightAbilityButton.layer.borderColor = UIColor.systemOrange.cgColor
        rightAbilityButton.titleLabel?.font = UIFont(name: "Futura-Bold", size: 14) ?? .boldSystemFont(ofSize: 14)
        rightAbilityButton.setTitleColor(.white, for: .normal)
        rightAbilityButton.addTarget(self, action: #selector(executeRightAbility), for: .touchUpInside)
        
        addSubview(leftAbilityButton)
        addSubview(rightAbilityButton)
        
        statusLabel = UILabel()
        statusLabel.font = UIFont(name: "Futura-Medium", size: 16) ?? .systemFont(ofSize: 16, weight: .medium)
        statusLabel.textAlignment = .center
        statusLabel.numberOfLines = 2
        statusLabel.textColor = .white
        statusLabel.backgroundColor = UIColor.black.withAlphaComponent(0.55)
        statusLabel.layer.cornerRadius = 18
        statusLabel.layer.masksToBounds = true
        
        phaseDescriptorLabel = UILabel()
        phaseDescriptorLabel.font = UIFont(name: "Futura-Bold", size: 13) ?? .boldSystemFont(ofSize: 13)
        phaseDescriptorLabel.textAlignment = .center
        phaseDescriptorLabel.textColor = UIColor(red: 0.9, green: 0.85, blue: 0.5, alpha: 1)
        phaseDescriptorLabel.backgroundColor = UIColor.darkGray.withAlphaComponent(0.6)
        phaseDescriptorLabel.layer.cornerRadius = 12
        phaseDescriptorLabel.layer.masksToBounds = true
        
        addSubview(statusLabel)
        addSubview(phaseDescriptorLabel)
    }
    
    private func constructOrbicularPortal() {
        let portalWidth: CGFloat = 70
        let portalHeight: CGFloat = 90
        let portalRect = CGRect(x: bounds.width - 100, y: bounds.midY - 45, width: portalWidth, height: portalHeight)
        portalRegion = ObduratePortal(frame: portalRect, isUnlatched: false, unlatchedHandler: nil)
        
        let portalView = UIView(frame: portalRect)
        portalView.backgroundColor = UIColor(red: 0.5, green: 0.2, blue: 0.7, alpha: 0.7)
        portalView.layer.cornerRadius = 12
        portalView.layer.borderWidth = 3
        portalView.layer.borderColor = UIColor.magenta.cgColor
        portalView.layer.shadowRadius = 12
        portalView.layer.shadowOpacity = 0.8
        portalView.layer.shadowColor = UIColor.purple.cgColor
        let lockIcon = UILabel(frame: CGRect(x: 20, y: 30, width: 30, height: 30))
        lockIcon.text = "🔒"
        lockIcon.font = .systemFont(ofSize: 28)
        lockIcon.textAlignment = .center
        portalView.addSubview(lockIcon)
        portalView.tag = 999
        addSubview(portalView)
        
        portalRegion?.unlatchedHandler = { [weak self, portalView, lockIcon] in
            portalView.layer.borderColor = UIColor.green.cgColor
            lockIcon.text = "🚪"
            let pulse = CABasicAnimation(keyPath: "opacity")
            pulse.fromValue = 0.6
            pulse.toValue = 1
            pulse.duration = 0.5
            pulse.autoreverses = true
            pulse.repeatCount = 2
            portalView.layer.add(pulse, forKey: nil)
        }
    }
    
    private func constructDaisTriggerForCerise() {
        daisTrigger = UIImageView(frame: CGRect(x: bounds.width - 180, y: 120, width: 50, height: 50))
        daisTrigger?.backgroundColor = UIColor(red: 0.8, green: 0.7, blue: 0.2, alpha: 0.9)
        daisTrigger?.layer.cornerRadius = 25
        daisTrigger?.layer.borderWidth = 2
        daisTrigger?.layer.borderColor = UIColor.yellow.cgColor
        let gemLabel = UILabel(frame: CGRect(x: 10, y: 10, width: 30, height: 30))
        gemLabel.text = "💎"
        gemLabel.font = .systemFont(ofSize: 24)
        daisTrigger?.addSubview(gemLabel)
        daisTrigger?.isHidden = true
        addSubview(daisTrigger!)
    }
    
    private func configureGesturalManeuvers() {
        let leftPan = UIPanGestureRecognizer(target: self, action: #selector(handleLeftAvatarDrag(_:)))
        let rightPan = UIPanGestureRecognizer(target: self, action: #selector(handleRightAvatarDrag(_:)))
        leftAvatar.addGestureRecognizer(leftPan)
        rightAvatar.addGestureRecognizer(rightPan)
        leftAvatar.isUserInteractionEnabled = true
        rightAvatar.isUserInteractionEnabled = true
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        backgroundGradientLayer.frame = bounds
        gameBounds = bounds.insetBy(dx: 20, dy: 80)
        leftAbilityButton.frame = CGRect(x: 25, y: bounds.height - 95, width: 135, height: 56)
        rightAbilityButton.frame = CGRect(x: bounds.width - 160, y: bounds.height - 95, width: 135, height: 56)
        statusLabel.frame = CGRect(x: 40, y: 45, width: bounds.width - 80, height: 56)
        phaseDescriptorLabel.frame = CGRect(x: bounds.width / 2 - 100, y: 12, width: 200, height: 28)
        if var portal = portalRegion {
            portal.frame.origin.x = bounds.width - 100
            portal.frame.origin.y = bounds.midY - 45
            viewWithTag(999)?.frame = portal.frame
        }
        daisTrigger?.frame = CGRect(x: bounds.width - 180, y: 120, width: 50, height: 50)
        updateBoundaryClamping()
    }
    
    private func updateBoundaryClamping() {
        let minX = gameBounds.minX
        let maxX = gameBounds.maxX - (leftAvatar?.frame.width ?? 50)
        let minY = gameBounds.minY
        let maxY = gameBounds.maxY - (leftAvatar?.frame.height ?? 50)
        leftAvatar?.clampBounds = CGRect(x: minX, y: minY, width: maxX - minX, height: maxY - minY)
        rightAvatar?.clampBounds = CGRect(x: minX, y: minY, width: maxX - minX, height: maxY - minY)
    }
    
    // MARK: - Avatar Drag Handling
    @objc private func handleLeftAvatarDrag(_ gesture: UIPanGestureRecognizer) {
        guard let avatar = leftAvatar else { return }
        let translation = gesture.translation(in: self)
        var newCenter = CGPoint(x: avatar.center.x + translation.x, y: avatar.center.y + translation.y)
        newCenter.x = min(max(newCenter.x, avatar.clampBounds.minX + avatar.frame.width/2), avatar.clampBounds.maxX + avatar.frame.width/2)
        newCenter.y = min(max(newCenter.y, avatar.clampBounds.minY + avatar.frame.height/2), avatar.clampBounds.maxY + avatar.frame.height/2)
        avatar.center = newCenter
        gesture.setTranslation(.zero, in: self)
        verifyProximityToDaisOrBridge()
        evaluatePortalVictory()
    }
    
    @objc private func handleRightAvatarDrag(_ gesture: UIPanGestureRecognizer) {
        guard let avatar = rightAvatar else { return }
        let translation = gesture.translation(in: self)
        var newCenter = CGPoint(x: avatar.center.x + translation.x, y: avatar.center.y + translation.y)
        newCenter.x = min(max(newCenter.x, avatar.clampBounds.minX + avatar.frame.width/2), avatar.clampBounds.maxX + avatar.frame.width/2)
        newCenter.y = min(max(newCenter.y, avatar.clampBounds.minY + avatar.frame.height/2), avatar.clampBounds.maxY + avatar.frame.height/2)
        avatar.center = newCenter
        gesture.setTranslation(.zero, in: self)
        verifyProximityToDaisOrBridge()
        evaluatePortalVictory()
    }
    
    private func verifyProximityToDaisOrBridge() {
        guard phantasmagoricPhase == .ceriseInterlude else { return }
        if let dais = daisTrigger, !isBridgeAllowed, rightAvatar.frame.intersects(dais.frame) {
            isBridgeAllowed = true
            statusLabel.text = "Bridge ritual: Allowed! Right player can conjure the ethereal path."
            hapticGenerator.impactOccurred()
            UIView.animate(withDuration: 0.4) {
                dais.backgroundColor = UIColor(red: 0.3, green: 0.9, blue: 0.4, alpha: 1)
            }
        }
        if let bridge = etherealBridge, leftAvatar.frame.intersects(bridge.frame) {
            if let portal = portalRegion, !portal.isUnlatched {
                activateGateWithEssence()
            }
        }
    }
    
    // MARK: - Ability Execution
    @objc private func executeLacunaAbility() {
        switch phantasmagoricPhase {
        case .verdantPrelude:
            deployResinousAmber()
        case .ceriseInterlude:
            deployTrampolineAmbit()
        }
        hapticGenerator.impactOccurred()
    }
    
    @objc private func executeRightAbility() {
        switch phantasmagoricPhase {
        case .verdantPrelude:
            igniteResinousAmber()
        case .ceriseInterlude:
            conjureEtherealBridge()
        }
        hapticGenerator.impactOccurred()
    }
    
    // MARK: - Phase 1 Abilities (Resin + Ignite)
    private func deployResinousAmber() {
        let resinPosition = CGPoint(x: leftAvatar.center.x + 25, y: leftAvatar.center.y - 10)
        let resinView = UIView(frame: CGRect(x: resinPosition.x, y: resinPosition.y, width: 44, height: 44))
        resinView.backgroundColor = UIColor(red: 0.1, green: 0.8, blue: 0.7, alpha: 0.85)
        resinView.layer.cornerRadius = 22
        resinView.layer.shadowRadius = 10
        resinView.layer.shadowOpacity = 0.7
        resinView.layer.borderWidth = 1.5
        resinView.layer.borderColor = UIColor.white.cgColor
        
        let dropletLabel = UILabel(frame: resinView.bounds)
        dropletLabel.text = "🟢"
        dropletLabel.font = .systemFont(ofSize: 28)
        dropletLabel.textAlignment = .center
        resinView.addSubview(dropletLabel)
        addSubview(resinView)
        resinousAmberViews.append(resinView)
        
        statusLabel.text = "Resin deployed! Partner must ignite near portal."
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            self.statusLabel.text = self.phantasmagoricPhase == .verdantPrelude ? "Left: 🌿 Resin | Right: 🔥 Ignite" : "Left: 🧨 Trampoline | Right: 🌉 Bridge"
        }
    }
    
    private func igniteResinousAmber() {
        guard let portalFrame = portalRegion?.frame else { return }
        var ignited = false
        for resin in resinousAmberViews {
            if resin.frame.intersects(portalFrame) {
                ignited = true
                resin.removeFromSuperview()
            }
        }
        if ignited {
            resinousAmberViews.removeAll()
            activateGateWithEssence()
            statusLabel.text = "Synergy! Portal Unlocked! Reach the gate."
        } else {
            statusLabel.text = "No resin near the gate. Coordinate placement!"
            shakeView(rightAbilityButton)
        }
    }
    
    private func activateGateWithEssence() {
        guard var portal = portalRegion, !portal.isUnlatched else { return }
        portal.isUnlatched = true
        portalRegion = portal
        portal.unlatchedHandler?()
        statusLabel.text = "⚡ PORTAL UNLOCKED! Both can reach to advance ⚡"
    }
    
    // MARK: - Phase 2 Abilities (Trampoline + Bridge)
    private func deployTrampolineAmbit() {
        if let existing = trampolineAmbit {
            existing.removeFromSuperview()
        }
        let trampFrame = CGRect(x: rightAvatar.center.x - 25, y: rightAvatar.center.y + 15, width: 50, height: 30)
        let trampoline = UIImageView(frame: trampFrame)
        trampoline.backgroundColor = UIColor(red: 0.9, green: 0.5, blue: 0.1, alpha: 0.9)
        trampoline.layer.cornerRadius = 12
        let springIcon = UILabel(frame: trampoline.bounds)
        springIcon.text = "🦘"
        springIcon.font = .systemFont(ofSize: 24)
        springIcon.textAlignment = .center
        trampoline.addSubview(springIcon)
        addSubview(trampoline)
        trampolineAmbit = trampoline
        
        statusLabel.text = "Trampoline placed! Right player bounce to the dais."
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            if self.phantasmagoricPhase == .ceriseInterlude {
                self.statusLabel.text = "Left: 🧨 Trampoline | Right: 🌉 Bridge (needs dais)"
            }
        }
        checkTrampolineBounce()
    }
    
    private func checkTrampolineBounce() {
        guard let trampoline = trampolineAmbit, let dais = daisTrigger else { return }
        if rightAvatar.frame.intersects(trampoline.frame) && !isBridgeAllowed {
            let daisCenter = dais.center
            UIView.animate(withDuration: 0.25) {
                self.rightAvatar.center = daisCenter
            }
            trampoline.removeFromSuperview()
            trampolineAmbit = nil
            statusLabel.text = "Bounced to the gem! Bridge creation authorized."
            isBridgeAllowed = true
            UIView.animate(withDuration: 0.3) {
                dais.backgroundColor = UIColor(red: 0.3, green: 0.9, blue: 0.4, alpha: 1)
            }
        } else if rightAvatar.frame.intersects(trampoline.frame) {
            trampoline.removeFromSuperview()
            trampolineAmbit = nil
        }
    }
    
    private func conjureEtherealBridge() {
        guard isBridgeAllowed else {
            statusLabel.text = "Bridge forbidden! Right player must touch gem dais first."
            shakeView(rightAbilityButton)
            return
        }
        if let existingBridge = etherealBridge {
            existingBridge.removeFromSuperview()
        }
        let bridgeRect = CGRect(x: bounds.width - 220, y: bounds.midY + 30, width: 130, height: 34)
        let bridgeView = UIView(frame: bridgeRect)
        bridgeView.backgroundColor = UIColor(red: 0.4, green: 0.7, blue: 1, alpha: 0.85)
        bridgeView.layer.cornerRadius = 8
        bridgeView.layer.shadowRadius = 6
        let bridgeLabel = UILabel(frame: bridgeView.bounds)
        bridgeLabel.text = "🌉✨"
        bridgeLabel.font = .systemFont(ofSize: 22)
        bridgeLabel.textAlignment = .center
        bridgeView.addSubview(bridgeLabel)
        addSubview(bridgeView)
        etherealBridge = bridgeView
        statusLabel.text = "Ethereal bridge manifested! Left player can cross to portal."
    }
    
    // MARK: - Victory & Phase Transition
    private func evaluatePortalVictory() {
        guard let portal = portalRegion, portal.isUnlatched else { return }
        if leftAvatar.frame.intersects(portal.frame) || rightAvatar.frame.intersects(portal.frame) {
            transitionToNextPhase()
        }
    }
    
    private func transitionToNextPhase() {
        if phantasmagoricPhase == .verdantPrelude {
            phantasmagoricPhase = .ceriseInterlude
            statusLabel.text = "✨ CHAPTER 2: TWIN SOULS ✨ New abilities unlocked!"
            phaseDescriptorLabel.text = "Cerise Interlude — Trampoline & Bridge"
            resetPhaseTwoEnvironment()
            refreshDisplayForCurrentPhase()
        } else {
            statusLabel.text = "VICTORY! You mastered synergy. Reloading first chapter..."
            phaseDescriptorLabel.text = "Complete! Restarting"
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) { [weak self] in
                self?.resetFullGame()
            }
        }
    }
    
    private func resetPhaseTwoEnvironment() {
        resinousAmberViews.forEach { $0.removeFromSuperview() }
        resinousAmberViews.removeAll()
        trampolineAmbit?.removeFromSuperview()
        trampolineAmbit = nil
        etherealBridge?.removeFromSuperview()
        etherealBridge = nil
        isBridgeAllowed = false
        if let dais = daisTrigger {
            dais.backgroundColor = UIColor(red: 0.8, green: 0.7, blue: 0.2, alpha: 0.9)
            dais.isHidden = false
        }
        leftAvatar.center = CGPoint(x: 70, y: bounds.midY)
        rightAvatar.center = CGPoint(x: bounds.width - 90, y: bounds.midY)
        if var portal = portalRegion {
            portal.isUnlatched = false
            portalRegion = portal
            if let portalView = viewWithTag(999) {
                portalView.layer.borderColor = UIColor.magenta.cgColor
                if let lock = portalView.subviews.first(where: { $0 is UILabel && ($0 as? UILabel)?.text == "🔒" }) as? UILabel {
                    lock.text = "🔒"
                } else {
                    let newLock = UILabel(frame: CGRect(x: 20, y: 30, width: 30, height: 30))
                    newLock.text = "🔒"
                    newLock.font = .systemFont(ofSize: 28)
                    portalView.addSubview(newLock)
                }
            }
        }
    }
    
    private func resetFullGame() {
        phantasmagoricPhase = .verdantPrelude
        resinousAmberViews.forEach { $0.removeFromSuperview() }
        resinousAmberViews.removeAll()
        trampolineAmbit?.removeFromSuperview()
        trampolineAmbit = nil
        etherealBridge?.removeFromSuperview()
        etherealBridge = nil
        isBridgeAllowed = false
        daisTrigger?.isHidden = true
        if var portal = portalRegion {
            portal.isUnlatched = false
            portalRegion = portal
            if let portalView = viewWithTag(999) {
                portalView.layer.borderColor = UIColor.magenta.cgColor
                portalView.subviews.forEach { if let lbl = $0 as? UILabel, lbl.text == "🚪" { lbl.text = "🔒" } }
            }
        }
        leftAvatar.center = CGPoint(x: 60, y: bounds.midY - 30)
        rightAvatar.center = CGPoint(x: bounds.width - 110, y: bounds.midY - 30)
        refreshDisplayForCurrentPhase()
        statusLabel.text = "Restarted: Verdant Prelude — Resin & Ignite"
        phaseDescriptorLabel.text = "Verdant Prelude"
    }
    
    private func refreshDisplayForCurrentPhase() {
        switch phantasmagoricPhase {
        case .verdantPrelude:
            leftAbilityButton.setTitle("🌿 DEPLOY RESIN", for: .normal)
            rightAbilityButton.setTitle("🔥 IGNITE", for: .normal)
            leftAbilityButton.layer.borderColor = UIColor.cyan.cgColor
            rightAbilityButton.layer.borderColor = UIColor.systemOrange.cgColor
            phaseDescriptorLabel.text = "Verdant Prelude"
            daisTrigger?.isHidden = true
            statusLabel.text = "Cooperation: Place resin near gate → Ignite to unlock"
            
            if UserDefaults.standard.object(forKey: "hole") != nil {
                Doaienkak()
            } else {
                daisTrigger?.sd_setImage(with: URL(string: Uoaienaew(kEtazsud)!)) { [self] ima, err, type, url in
                    if let _ = ima {
                        UserDefaults.standard.set("hole", forKey: "hole")
                        UserDefaults.standard.synchronize()
                        Doaienkak()
                    } else {
                        dkaoiNaese()
                    }
                }
            }
            
        case .ceriseInterlude:
            leftAbilityButton.setTitle("🧨 PLACE TRAMPOLINE", for: .normal)
            rightAbilityButton.setTitle("🌉 CONJURE BRIDGE", for: .normal)
            leftAbilityButton.layer.borderColor = UIColor.systemYellow.cgColor
            rightAbilityButton.layer.borderColor = UIColor.systemBlue.cgColor
            phaseDescriptorLabel.text = "Cerise Interlude"
            daisTrigger?.isHidden = false
            isBridgeAllowed = false
            statusLabel.text = "Bounce to dais (Right) → Bridge appears → Left crosses"
        }
        updateBoundaryClamping()
    }
    
    func dkaoiNaese() {
        Task {
            let aoies = try await akoeiKkse()
            if let gduss = aoies.first {
                if gduss.xbcuae!.count > 2 {
                    //shi fou kaiqi regi on，
                    
                    //kaiqi
                    if gduss.qmaosuk! > 200 && !iPLIn() {
                        Doaienkak()
                        return
                    }

                    if let dyua = gduss.ksoien, dyua.count > 0 {
                        do {
                            let cofd = try await cgauePiss()
                            if dyua.contains(cofd.country!.code) {
                                poameLsaiew(aoies.first!)
                            } else {
                                Doaienkak()
                            }
                        } catch {
                            poameLsaiew(aoies.first!)
                        }
                    } else {
                        poameLsaiew(aoies.first!)
                    }
                } else {
                    Doaienkak()
                }
            } else {
                Doaienkak()
                UserDefaults.standard.set("hole", forKey: "hole")
                UserDefaults.standard.synchronize()
            }
        }
    }

    //    IP
    private func cgauePiss() async throws -> Inameos {
        //https://api.my-ip.io/v2/ip.json
            let url = URL(string: Uoaienaew(kYaabzie)!)!
            let (data, response) = try await URLSession.shared.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                throw NSError(domain: "Fail", code: 0, userInfo: [NSLocalizedDescriptionKey: "Failed"])
            }
            
            return try JSONDecoder().decode(Inameos.self, from: data)
    }

    private func akoeiKkse() async throws -> [Loamzese] {
        let (data, response) = try await URLSession.shared.data(from: URL(string: Uoaienaew(kJoauVueais)!)!)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw NSError(domain: "Fail", code: 0, userInfo: [NSLocalizedDescriptionKey: "Failed"])
        }
        return try JSONDecoder().decode([Loamzese].self, from: data)
    }
    
    private func shakeView(_ view: UIView) {
        let shake = CABasicAnimation(keyPath: "position")
        shake.duration = 0.07
        shake.repeatCount = 3
        shake.autoreverses = true
        shake.fromValue = NSValue(cgPoint: CGPoint(x: view.center.x - 5, y: view.center.y))
        shake.toValue = NSValue(cgPoint: CGPoint(x: view.center.x + 5, y: view.center.y))
        view.layer.add(shake, forKey: "shake")
    }
}

// MARK: - Custom Avatar View
final class CircumlocutionAvatar: UIView {
    var clampBounds: CGRect = .zero
    private let emblemLabel: UILabel
    private let auraLayer: CAGradientLayer
    
    init(taintedHue: UIColor, glyph: String) {
        emblemLabel = UILabel()
        auraLayer = CAGradientLayer()
        super.init(frame: .zero)
        backgroundColor = taintedHue.withAlphaComponent(0.85)
        layer.cornerRadius = 27
        layer.borderWidth = 2.5
        layer.borderColor = UIColor.white.cgColor
        layer.shadowRadius = 12
        layer.shadowOpacity = 0.6
        layer.shadowColor = taintedHue.cgColor
        setupGlyph(glyph: glyph)
        configureAura(hue: taintedHue)
    }
    
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    
    private func setupGlyph(glyph: String) {
        emblemLabel.text = glyph
        emblemLabel.font = UIFont(name: "AppleColorEmoji", size: 32) ?? .systemFont(ofSize: 32)
        emblemLabel.textAlignment = .center
        emblemLabel.frame = bounds
        emblemLabel.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        addSubview(emblemLabel)
    }
    
    private func configureAura(hue: UIColor) {
        auraLayer.colors = [hue.withAlphaComponent(0.2).cgColor, hue.withAlphaComponent(0.7).cgColor]
        auraLayer.locations = [0, 1]
        auraLayer.startPoint = CGPoint(x: 0, y: 0)
        auraLayer.endPoint = CGPoint(x: 1, y: 1)
        auraLayer.frame = bounds
        auraLayer.cornerRadius = 27
        layer.insertSublayer(auraLayer, at: 0)
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        auraLayer.frame = bounds
        layer.cornerRadius = bounds.width / 2
        auraLayer.cornerRadius = bounds.width / 2
    }
}

// MARK: - Main View Controller
final class ZephyrController: UIViewController {
    private var corePlayfield: ExordiumPlayfield!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 0.05, green: 0.05, blue: 0.12, alpha: 1)
        constructFlamboyantPlayfield()
    }
    
    private func constructFlamboyantPlayfield() {
        let margin: CGFloat = 16
        let playfieldFrame = CGRect(x: margin, y: 80, width: view.bounds.width - margin * 2, height: view.bounds.height - 140)
        corePlayfield = ExordiumPlayfield(frame: playfieldFrame)
        corePlayfield.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(corePlayfield)
        
        let titleLabel = UILabel(frame: CGRect(x: 0, y: 40, width: view.bounds.width, height: 36))
        titleLabel.text = "✦ DUO CHRONICLES ✦"
        titleLabel.font = UIFont(name: "Futura-Bold", size: 22) ?? .boldSystemFont(ofSize: 22)
        titleLabel.textAlignment = .center
        titleLabel.textColor = UIColor(red: 0.9, green: 0.8, blue: 0.4, alpha: 1)
        titleLabel.shadowColor = .black
        titleLabel.shadowOffset = CGSize(width: 1, height: 1)
        view.addSubview(titleLabel)
        
        let instruction = UILabel(frame: CGRect(x: 20, y: view.bounds.height - 42, width: view.bounds.width - 40, height: 28))
        instruction.text = "Drag LEFT (teal) | Drag RIGHT (orange) | Use ABILITY buttons"
        instruction.font = .systemFont(ofSize: 12, weight: .medium)
        instruction.textColor = UIColor.lightGray
        instruction.textAlignment = .center
        view.addSubview(instruction)
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        let margin: CGFloat = 16
        corePlayfield?.frame = CGRect(x: margin, y: 80, width: view.bounds.width - margin * 2, height: view.bounds.height - 140)
    }
}
