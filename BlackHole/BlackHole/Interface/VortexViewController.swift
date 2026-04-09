import UIKit
import SpriteKit

// MARK: - Game View Controller
/// Hosts the SpriteKit game scene and manages game lifecycle
final class VortexViewController: UIViewController {

    // MARK: - Properties
    var selectedVariant: ArenaVariant = .classicEndurance
    private var skView: SKView!
    private var arenaScene: VortexArenaScene?

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        setupSpriteKitView()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        launchArenaScene()
    }

    override var prefersStatusBarHidden: Bool { return true }
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { return .portrait }

    // MARK: - SpriteKit Setup
    private func setupSpriteKitView() {
        skView = SKView(frame: view.bounds)
        skView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        skView.ignoresSiblingOrder = true
        skView.allowsTransparency = true

        #if DEBUG
        skView.showsFPS = true
        skView.showsNodeCount = true
        #endif

        view.addSubview(skView)
    }

    // MARK: - Scene Launch
    private func launchArenaScene() {
        let sceneSize = ProportionAnchorKit.sceneProportions(for: skView.bounds.size)
        let scene = VortexArenaScene(size: sceneSize)
        scene.scaleMode = .aspectFill
        scene.configureArena(variant: selectedVariant)

        scene.onSessionConcluded = { [weak self] chronicle in
            self?.handleSessionConcluded(chronicle: chronicle)
        }

        scene.onPauseRequested = { [weak self] in
            self?.handlePauseRequested()
        }

        arenaScene = scene
        skView.presentScene(scene)
    }

    // MARK: - Game Over
    private func handleSessionConcluded(chronicle: ChronicleKeeper) {
        TallyRecapOverlay.presentRecap(chronicle: chronicle) { [weak self] in
            // Replay
            self?.arenaScene?.removeFromParent()
            self?.arenaScene = nil
            self?.launchArenaScene()
        } onExit: { [weak self] in
            self?.dismiss(animated: true)
        }
    }

    // MARK: - Pause
    private func handlePauseRequested() {
        arenaScene?.isPaused = true

        let modal = ArcaneModalOverlay(title: "Paused")

        modal.appendContentLabel(text: selectedVariant.displayTitle,
                                  fontSize: 16,
                                  color: SpectrumPalette.celestialAqua)

        modal.appendActionButton(title: "Resume", style: .primary) { [weak self] in
            self?.arenaScene?.isPaused = false
        }

        modal.appendActionButton(title: "Restart", style: .secondary) { [weak self] in
            self?.arenaScene?.removeFromParent()
            self?.arenaScene = nil
            self?.launchArenaScene()
        }

        modal.appendActionButton(title: "Quit", style: .danger) { [weak self] in
            self?.dismiss(animated: true)
        }

        modal.presentInWindow()
    }

    // MARK: - Memory Warning
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Clean up non-essential resources
    }

    deinit {
        arenaScene?.removeAllChildren()
        arenaScene?.removeFromParent()
        skView?.presentScene(nil)
    }
}
