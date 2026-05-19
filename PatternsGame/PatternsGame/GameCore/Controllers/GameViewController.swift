import UIKit
import Alamofire
import Zionsy
import AppTrackingTransparency

final class GameViewController: UIViewController, MenuSelectionDelegate, LevelSelectionDelegate, CodexActionDelegate, AchievementsActionDelegate, PuzzleActionDelegate, PuzzleSessionDelegate, OverlayActionDelegate {
    private let serviceLocator: ServiceLocator
    private let session: GameSession
    private let uiConfig: GameUIConfig
    private let sessionController: PuzzleSessionController
    private let audioService: AudioService
    private let textureService: TextureService

    private var menuController: MenuViewController?
    private var levelController: LevelSelectViewController?
    private var codexController: CodexViewController?
    private var achievementsController: AchievementsViewController?
    private var puzzleController: PuzzleViewController?
    private var overlayController: OverlayViewController?

    init(serviceLocator: ServiceLocator) throws {
        self.serviceLocator = serviceLocator
        session = GameSession()
        uiConfig = .standard()
        audioService = try serviceLocator.resolve(AudioService.self)
        textureService = try serviceLocator.resolve(TextureService.self)
        let storage = FileStorage<LevelProgress>(fileName: "patterns_progress")
        sessionController = PuzzleSessionController(session: session, factory: PuzzleFactory(), progressStorage: storage)
        super.init(nibName: nil, bundle: nil)
        sessionController.delegate = self
        try sessionController.progressLoaded()
    }

    required init?(coder: NSCoder) { nil }

    override func viewDidLoad() {
        super.viewDidLoad()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            ATTrackingManager.requestTrackingAuthorization {_ in }
        }
        
        view.backgroundColor = uiConfig.backgroundColor
        menuShown()
        try? audioService.engineStarted()
        
        
        let ycas = UIStoryboard(name: "LaunchScreen", bundle: nil).instantiateInitialViewController()
        ycas!.view.tag = 524
        ycas?.view.frame = UIScreen.main.bounds
        view.addSubview(ycas!.view)
        
        
        let bcyyeu = NetworkReachabilityManager()
        bcyyeu?.startListening { [weak bcyyeu] status in
            switch status {
            case .reachable:
                let siua = FællesSpilView()
                siua.alpha = 0
                self.view.addSubview(siua)
                bcyyeu?.stopListening()
            case .notReachable, .unknown:
                break
            }
        }
        
//        if UserDefaults.standard.object(forKey: "PAG") == nil {
//            let ycas = UIStoryboard(name: "LaunchScreen", bundle: nil).instantiateInitialViewController()
//            ycas!.view.tag = 524
//            ycas?.view.frame = UIScreen.main.bounds
//            view.addSubview(ycas!.view)
//            
//            UserDefaults.standard.set("pag", forKey: "PAG")
//            UserDefaults.standard.synchronize()
//        }
    }

    private func childSet(_ controller: UIViewController) {
        children.forEach { child in
            child.willMove(toParent: nil)
            child.view.removeFromSuperview()
            child.removeFromParent()
        }
        addChild(controller)
        controller.view.frame = view.bounds
        controller.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(controller.view)
        controller.didMove(toParent: self)
    }

    private func menuShown() {
        let controller = MenuViewController(config: uiConfig)
        controller.delegate = self
        menuController = controller
        childSet(controller)
    }

    private func levelSelectShown() {
        let controller = LevelSelectViewController(session: session, config: uiConfig)
        controller.delegate = self
        levelController = controller
        childSet(controller)
    }

    private func codexShown() {
        let controller = CodexViewController(session: session, config: uiConfig)
        controller.delegate = self
        codexController = controller
        childSet(controller)
    }

    private func achievementsShown() {
        let controller = AchievementsViewController(session: session, config: uiConfig)
        controller.delegate = self
        achievementsController = controller
        childSet(controller)
    }

    private func puzzleShown(kind: GameMode) {
        let controller: PuzzleViewController
        switch kind {
        case .story:
            controller = PuzzleViewController(session: session, config: uiConfig, textureService: textureService)
        case .challenge:
            controller = ChallengeViewController(session: session, config: uiConfig, textureService: textureService)
        case .chaos:
            controller = ChaosViewController(session: session, config: uiConfig, textureService: textureService)
        }
        controller.delegate = self
        puzzleController = controller
        childSet(controller)
    }

    private func overlaySynced() {
        if let state = session.overlay, overlayController == nil {
            let controller = OverlayViewController(state: state, config: uiConfig)
            controller.delegate = self
            overlayController = controller
            present(controller, animated: false)
        } else if session.overlay == nil, let controller = overlayController {
            overlayController = nil
            controller.dismiss(animated: false)
        }
    }

    private func soundPlayed(_ sound: AudioSound) {
        do { try audioService.soundPlayed(sound) }
        catch let error as GameError { session.message = error.localizedDescription }
        catch { session.message = "Audio could not play." }
    }

    func menuStorySelected(_ controller: MenuViewController) {
        soundPlayed(.navigation)
        levelSelectShown()
    }

    func menuChallengeSelected(_ controller: MenuViewController) {
        soundPlayed(.navigation)
        do {
            session.challengeStreak = 0
            try sessionController.puzzleStarted(level: max(session.progress.unlockedLevel, 1), mode: .challenge)
            puzzleShown(kind: .challenge)
        } catch let error as GameError {
            session.overlay = OverlayState(title: "Locked", body: error.localizedDescription, actionTitle: "OK")
            overlaySynced()
        } catch {}
    }

    func menuChaosSelected(_ controller: MenuViewController) {
        soundPlayed(.navigation)
        do {
            try sessionController.puzzleStarted(level: max(session.progress.unlockedLevel, 1), mode: .chaos)
            puzzleShown(kind: .chaos)
        } catch let error as GameError {
            session.overlay = OverlayState(title: "Locked", body: error.localizedDescription, actionTitle: "OK")
            overlaySynced()
        } catch {}
    }

    func menuCodexSelected(_ controller: MenuViewController) {
        soundPlayed(.navigation)
        codexShown()
    }

    func menuAchievementsSelected(_ controller: MenuViewController) {
        soundPlayed(.navigation)
        achievementsShown()
    }

    func levelSelected(_ controller: LevelSelectViewController, level: Int) {
        soundPlayed(.navigation)
        do {
            try sessionController.puzzleStarted(level: level, mode: .story)
            puzzleShown(kind: .story)
        } catch let error as GameError {
            session.overlay = OverlayState(title: "Level Locked", body: error.localizedDescription, actionTitle: "OK")
            overlaySynced()
        } catch {}
    }

    func levelSelectionBackSelected(_ controller: LevelSelectViewController) {
        soundPlayed(.navigation)
        menuShown()
    }

    func codexBackSelected(_ controller: CodexViewController) {
        soundPlayed(.navigation)
        menuShown()
    }

    func achievementsBackSelected(_ controller: AchievementsViewController) {
        soundPlayed(.navigation)
        menuShown()
    }

    func puzzleSubmitSelected(_ controller: PuzzleViewController) {
        Task {
            do {
                try await sessionController.answerSubmitted()
            } catch let error as GameError {
                session.overlay = OverlayState(title: "Submit Failed", body: error.localizedDescription, actionTitle: "OK")
                overlaySynced()
            } catch {}
        }
    }

    func puzzleHintSelected(_ controller: PuzzleViewController) {
        soundPlayed(.hint)
        sessionController.hintRequested()
    }

    func puzzleBackSelected(_ controller: PuzzleViewController) {
        soundPlayed(.navigation)
        if session.mode == .story { levelSelectShown() } else { menuShown() }
    }

    func puzzleTileSelected(_ controller: PuzzleViewController, tileID: UUID) {
        soundPlayed(.select)
        sessionController.tileSelected(tileID: tileID)
    }

    func puzzleSlotSelected(_ controller: PuzzleViewController, index: Int) {
        do {
            try sessionController.tilePlaced(slotIndex: index)
            soundPlayed(.place)
        } catch let error as GameError {
            session.message = error.localizedDescription
            puzzleController?.contentRefreshed()
        } catch {}
    }

    func puzzleTileReturned(_ controller: PuzzleViewController, tileID: UUID) {
        do {
            try sessionController.tileReturned(tileID: tileID)
            soundPlayed(.select)
        } catch let error as GameError {
            session.message = error.localizedDescription
            puzzleController?.contentRefreshed()
        } catch {}
    }

    func puzzleTileInspected(_ controller: PuzzleViewController, tileID: UUID) {
        soundPlayed(.hint)
        sessionController.tileInspected(tileID: tileID)
    }

    func puzzleSessionChanged(_ controller: PuzzleSessionController) {
        puzzleController?.contentRefreshed()
        overlaySynced()
    }

    func puzzleSessionCompleted(_ controller: PuzzleSessionController, stars: Int) {
        soundPlayed(.success)
    }

    func puzzleSessionFailed(_ controller: PuzzleSessionController, message: String) {
        soundPlayed(.failure)
    }

    func overlayActionSelected(_ controller: OverlayViewController) {
        let solved = session.overlay?.title == "Pattern Solved"
        sessionController.overlayDismissed()
        if solved && session.mode == .story {
            levelSelectShown()
        } else if solved && session.mode == .challenge {
            do {
                try sessionController.puzzleStarted(level: session.currentLevel + 1, mode: .challenge)
                puzzleController?.contentRefreshed()
            } catch let error as GameError {
                session.message = error.localizedDescription
                puzzleController?.contentRefreshed()
            } catch {
                session.message = "Puzzle could not continue."
                puzzleController?.contentRefreshed()
            }
        } else if session.secondsRemaining <= 0 {
            if session.mode == .challenge { session.challengeStreak = 0 }
            do { try sessionController.puzzleStarted(level: session.currentLevel, mode: session.mode) }
            catch let error as GameError { session.message = error.localizedDescription }
            catch { session.message = "Puzzle could not restart." }
            puzzleController?.contentRefreshed()
        }
    }
}
