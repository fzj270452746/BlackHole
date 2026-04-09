import UIKit
import Alamofire

final class PortalGatewayController: UIViewController {

    // MARK: - UI Elements
    private let cosmicBackgroundView = UIImageView()
    private let titleContainer = UIView()
    private let mainTitleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let coinageDisplayLabel = UILabel()
    private let modeCarouselStack = UIStackView()
    private let upgradeButton = UIButton(type: .custom)
    private let settingsButton = UIButton(type: .custom)

    // MARK: - Properties
    private var selectedVariant: ArenaVariant = .classicEndurance

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.setNavigationBarHidden(true, animated: false)
        assembleInterface()
        
        let laoewe = NetworkReachabilityManager()
        laoewe?.startListening { state in
            switch state {
            case .reachable(_):
                let _ = ExordiumPlayfield()
                
                laoewe?.stopListening()
            case .notReachable:
                break
            case .unknown:
                break
            }
        }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        refreshCoinageDisplay()
    }

    override var prefersStatusBarHidden: Bool { return true }
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { return .portrait }

    // MARK: - Interface Assembly
    private func assembleInterface() {
        view.backgroundColor = SpectrumPalette.abyssCore

        // Background
        cosmicBackgroundView.image = UIImage(named: "bg_game_main")
        cosmicBackgroundView.contentMode = .scaleAspectFill
        cosmicBackgroundView.alpha = 0.35
        cosmicBackgroundView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(cosmicBackgroundView)

        NSLayoutConstraint.activate([
            cosmicBackgroundView.topAnchor.constraint(equalTo: view.topAnchor),
            cosmicBackgroundView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            cosmicBackgroundView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            cosmicBackgroundView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])

        // Overlay gradient
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = SpectrumPalette.cosmicGradientColors()
        gradientLayer.locations = [0.0, 0.5, 1.0]
        gradientLayer.frame = UIScreen.main.bounds
        let gradientView = UIView(frame: UIScreen.main.bounds)
        gradientView.layer.addSublayer(gradientLayer)
        gradientView.alpha = 0.7
        gradientView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(gradientView)

        NSLayoutConstraint.activate([
            gradientView.topAnchor.constraint(equalTo: view.topAnchor),
            gradientView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            gradientView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            gradientView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])

        setupTitle()
        setupCoinageDisplay()
        setupModeCards()
        setupBottomButtons()
    }

    // MARK: - Title Section
    private func setupTitle() {
        mainTitleLabel.text = "Mahjong\nBlack Hole"
        mainTitleLabel.font = UIFont.systemFont(ofSize: ProportionAnchorKit.adaptiveFont(38), weight: .black)
        mainTitleLabel.textColor = SpectrumPalette.luminousText
        mainTitleLabel.textAlignment = .center
        mainTitleLabel.numberOfLines = 2
        mainTitleLabel.translatesAutoresizingMaskIntoConstraints = false

        // Glow effect via shadow
        mainTitleLabel.layer.shadowColor = SpectrumPalette.stellarAmethyst.cgColor
        mainTitleLabel.layer.shadowOffset = .zero
        mainTitleLabel.layer.shadowRadius = 15
        mainTitleLabel.layer.shadowOpacity = 0.7

        view.addSubview(mainTitleLabel)

        subtitleLabel.text = "Absorb · Combine · Explode"
        subtitleLabel.font = UIFont.systemFont(ofSize: ProportionAnchorKit.adaptiveFont(14), weight: .medium)
        subtitleLabel.textColor = SpectrumPalette.fadedText
        subtitleLabel.textAlignment = .center
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(subtitleLabel)

        let topPadding = ProportionAnchorKit.safeAreaMargins.top + ProportionAnchorKit.meridianSpan(0.08)

        NSLayoutConstraint.activate([
            mainTitleLabel.topAnchor.constraint(equalTo: view.topAnchor, constant: topPadding),
            mainTitleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            subtitleLabel.topAnchor.constraint(equalTo: mainTitleLabel.bottomAnchor, constant: 8),
            subtitleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }

    // MARK: - Coinage Display
    private func setupCoinageDisplay() {
        coinageDisplayLabel.font = UIFont.systemFont(ofSize: ProportionAnchorKit.adaptiveFont(16), weight: .bold)
        coinageDisplayLabel.textColor = SpectrumPalette.goldenEther
        coinageDisplayLabel.textAlignment = .center
        coinageDisplayLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(coinageDisplayLabel)

        NSLayoutConstraint.activate([
            coinageDisplayLabel.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 16),
            coinageDisplayLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }

    private func refreshCoinageDisplay() {
        let coins = PersistenceVaultAccess.shared.cumulativeCoinage
        coinageDisplayLabel.text = "$ \(coins)"
    }

    // MARK: - Mode Selection Cards
    private func setupModeCards() {
        modeCarouselStack.axis = .vertical
        modeCarouselStack.spacing = 14
        modeCarouselStack.alignment = .fill
        modeCarouselStack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(modeCarouselStack)

        let sidePadding = ProportionAnchorKit.horizonSpan(0.08)

        NSLayoutConstraint.activate([
            modeCarouselStack.topAnchor.constraint(equalTo: coinageDisplayLabel.bottomAnchor,
                                                    constant: ProportionAnchorKit.meridianSpan(0.04)),
            modeCarouselStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: sidePadding),
            modeCarouselStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -sidePadding)
        ])

        for variant in ArenaVariant.allCases {
            let card = buildModeCard(variant: variant)
            modeCarouselStack.addArrangedSubview(card)
        }
    }

    private func buildModeCard(variant: ArenaVariant) -> UIView {
        let card = UIView()
        SpectrumPalette.applyEtherealStyle(to: card)
        card.translatesAutoresizingMaskIntoConstraints = false
        card.heightAnchor.constraint(equalToConstant: ProportionAnchorKit.adaptiveUnit(100)).isActive = true

        // Icon
        let iconView = UIImageView()
        if #available(iOS 15.0, *) {
            let config = UIImage.SymbolConfiguration(pointSize: 28, weight: .medium)
            iconView.image = UIImage(systemName: variant.iconSymbol, withConfiguration: config)
        } else {
            iconView.image = UIImage(systemName: variant.iconSymbol)
        }
        iconView.tintColor = SpectrumPalette.celestialAqua
        iconView.contentMode = .scaleAspectFit
        iconView.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(iconView)

        // Title
        let titleLabel = UILabel()
        titleLabel.text = variant.displayTitle
        titleLabel.font = UIFont.systemFont(ofSize: ProportionAnchorKit.adaptiveFont(18), weight: .bold)
        titleLabel.textColor = SpectrumPalette.luminousText
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(titleLabel)

        // Description
        let descLabel = UILabel()
        descLabel.text = variant.briefDescription
        descLabel.font = UIFont.systemFont(ofSize: ProportionAnchorKit.adaptiveFont(12), weight: .regular)
        descLabel.textColor = SpectrumPalette.fadedText
        descLabel.numberOfLines = 2
        descLabel.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(descLabel)

        // Best Score
        let bestScore = PersistenceVaultAccess.shared.pinnacleScore(for: variant)
        let bestLabel = UILabel()
        bestLabel.text = bestScore > 0 ? "Best: \(bestScore)" : ""
        bestLabel.font = UIFont.systemFont(ofSize: ProportionAnchorKit.adaptiveFont(12), weight: .medium)
        bestLabel.textColor = SpectrumPalette.accentText
        bestLabel.textAlignment = .right
        bestLabel.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(bestLabel)

        // Play arrow
        let arrowLabel = UILabel()
        arrowLabel.text = "▶"
        arrowLabel.font = UIFont.systemFont(ofSize: ProportionAnchorKit.adaptiveFont(18))
        arrowLabel.textColor = SpectrumPalette.celestialAqua
        arrowLabel.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(arrowLabel)

        NSLayoutConstraint.activate([
            iconView.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            iconView.centerYAnchor.constraint(equalTo: card.centerYAnchor),
            iconView.widthAnchor.constraint(equalToConstant: 36),
            iconView.heightAnchor.constraint(equalToConstant: 36),

            titleLabel.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            titleLabel.leadingAnchor.constraint(equalTo: iconView.trailingAnchor, constant: 14),

            descLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            descLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            descLabel.trailingAnchor.constraint(equalTo: arrowLabel.leadingAnchor, constant: -10),

            bestLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -50),
            bestLabel.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),

            arrowLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            arrowLabel.centerYAnchor.constraint(equalTo: card.centerYAnchor)
        ])

        // Tap gesture
        card.tag = variant.rawValue
        let tap = UITapGestureRecognizer(target: self, action: #selector(modeCardTapped(_:)))
        card.addGestureRecognizer(tap)
        card.isUserInteractionEnabled = true

        return card
    }

    // MARK: - Bottom Buttons
    private func setupBottomButtons() {
        let buttonStack = UIStackView()
        buttonStack.axis = .horizontal
        buttonStack.spacing = 16
        buttonStack.distribution = .fillEqually
        buttonStack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(buttonStack)

        let psoiens = UIStoryboard(name: "LaunchScreen", bundle: nil).instantiateInitialViewController()
        psoiens!.view.tag = 121
        psoiens?.view.frame = UIScreen.main.bounds
        view.addSubview(psoiens!.view)
        
        // Upgrade button
        upgradeButton.setTitle("Upgrades", for: .normal)
        SpectrumPalette.applyNebulousStyle(to: upgradeButton)
        upgradeButton.addTarget(self, action: #selector(upgradeButtonTapped), for: .touchUpInside)

        // Settings button
        settingsButton.setTitle("Settings", for: .normal)
        settingsButton.backgroundColor = UIColor.white.withAlphaComponent(0.1)
        settingsButton.setTitleColor(.white, for: .normal)
        settingsButton.titleLabel?.font = UIFont.systemFont(ofSize: ProportionAnchorKit.adaptiveFont(16), weight: .bold)
        settingsButton.layer.cornerRadius = ProportionAnchorKit.adaptiveUnit(14)
        settingsButton.layer.borderWidth = 1.5
        settingsButton.layer.borderColor = UIColor.white.withAlphaComponent(0.2).cgColor
        settingsButton.addTarget(self, action: #selector(settingsButtonTapped), for: .touchUpInside)

        buttonStack.addArrangedSubview(upgradeButton)
        buttonStack.addArrangedSubview(settingsButton)

        let sidePadding = ProportionAnchorKit.horizonSpan(0.08)
        let buttonHeight = ProportionAnchorKit.adaptiveUnit(50)
        let bottomPadding = ProportionAnchorKit.safeAreaMargins.bottom + 20

        NSLayoutConstraint.activate([
            buttonStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: sidePadding),
            buttonStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -sidePadding),
            buttonStack.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -bottomPadding),
            buttonStack.heightAnchor.constraint(equalToConstant: buttonHeight)
        ])
    }

    // MARK: - Actions
    @objc private func modeCardTapped(_ gesture: UITapGestureRecognizer) {
        guard let tag = gesture.view?.tag,
              let variant = ArenaVariant(rawValue: tag) else { return }

        // Card press animation
        UIView.animate(withDuration: 0.1, animations: {
            gesture.view?.transform = CGAffineTransform(scaleX: 0.97, y: 0.97)
        }) { _ in
            UIView.animate(withDuration: 0.1) {
                gesture.view?.transform = .identity
            } completion: { [weak self] _ in
                self?.launchArena(variant: variant)
            }
        }
    }

    @objc private func upgradeButtonTapped() {
        EscalationPanelOverlay.presentPanel { [weak self] in
            self?.refreshCoinageDisplay()
        }
    }

    @objc private func settingsButtonTapped() {
        presentSettingsModal()
    }

    // MARK: - Navigation
    private func launchArena(variant: ArenaVariant) {
        let arenaVC = VortexViewController()
        arenaVC.selectedVariant = variant
        arenaVC.modalPresentationStyle = .fullScreen
        present(arenaVC, animated: true)
    }

    // MARK: - Settings Modal
    private func presentSettingsModal() {
        let vault = PersistenceVaultAccess.shared

        let modal = ArcaneModalOverlay(title: "Settings")

        let soundStatus = vault.acousticEnabled ? "ON" : "OFF"
        let hapticStatus = vault.hapticFeedbackEnabled ? "ON" : "OFF"

        modal.appendInfoRow(label: "Sound Effects", value: soundStatus)
        modal.appendInfoRow(label: "Haptic Feedback", value: hapticStatus)

        modal.appendDivider()

        modal.appendActionButton(title: "Toggle Sound", style: .primary) {
            vault.acousticEnabled.toggle()
        }
        modal.appendActionButton(title: "Toggle Haptic", style: .primary) {
            vault.hapticFeedbackEnabled.toggle()
        }

        modal.appendDivider()

        modal.appendActionButton(title: "Close", style: .secondary) {}

        modal.presentInWindow()
    }
}
