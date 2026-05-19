import MetalKit
import UIKit

protocol PuzzleActionDelegate: AnyObject {
    func puzzleSubmitSelected(_ controller: PuzzleViewController)
    func puzzleHintSelected(_ controller: PuzzleViewController)
    func puzzleBackSelected(_ controller: PuzzleViewController)
    func puzzleTileSelected(_ controller: PuzzleViewController, tileID: UUID)
    func puzzleSlotSelected(_ controller: PuzzleViewController, index: Int)
    func puzzleTileReturned(_ controller: PuzzleViewController, tileID: UUID)
    func puzzleTileInspected(_ controller: PuzzleViewController, tileID: UUID)
}

class PuzzleViewController: UIViewController, MetalGameViewDelegate, GameRendererDelegate {
    weak var delegate: PuzzleActionDelegate?

    private let session: GameSession
    private let config: GameUIConfig
    private let textureService: TextureService
    private var metalView: MetalGameView!
    private var renderer: GameRenderer?
    private let titleLabel = UILabel()
    private let chapterLabel = UILabel()
    private let messageLabel = UILabel()
    private let scoreLabel = UILabel()
    private let timerLabel = UILabel()

    init(session: GameSession, config: GameUIConfig, textureService: TextureService) {
        self.session = session
        self.config = config
        self.textureService = textureService
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { nil }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = config.backgroundColor
        metalView = MetalGameView(frame: .zero)
        metalView.translatesAutoresizingMaskIntoConstraints = false
        metalView.touchDelegate = self
        let inspectGesture = UILongPressGestureRecognizer(target: self, action: #selector(tileInspected(_:)))
        inspectGesture.minimumPressDuration = 0.35
        metalView.addGestureRecognizer(inspectGesture)
        view.addSubview(metalView)
        let grid = TileGridView(config: config)
        grid.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(grid)
        headerAdded()
        footerAdded()
        do {
            let gameRenderer = try GameRenderer(view: metalView, session: session, textureService: textureService, config: .standard())
            gameRenderer.delegate = self
            renderer = gameRenderer
            metalView.renderer = gameRenderer
        } catch let error as GameError {
            session.overlay = OverlayState(title: "Render Error", body: error.localizedDescription, actionTitle: "OK")
        } catch {
            session.overlay = OverlayState(title: "Render Error", body: "Unknown render error.", actionTitle: "OK")
        }
        NSLayoutConstraint.activate([
            metalView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            metalView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            metalView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: config.headerHeight),
            metalView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -config.footerHeight),
            grid.leadingAnchor.constraint(equalTo: metalView.leadingAnchor),
            grid.trailingAnchor.constraint(equalTo: metalView.trailingAnchor),
            grid.topAnchor.constraint(equalTo: metalView.topAnchor),
            grid.bottomAnchor.constraint(equalTo: metalView.bottomAnchor)
        ])
        contentRefreshed()
    }

    func contentRefreshed() {
        chapterLabel.text = session.board.map { board in
            board.specialRule == .none ? "\(board.chapterTitle) · Level \(board.level)" : "\(board.chapterTitle) · Level \(board.level) · \(board.specialRule.title)"
        } ?? "Mahjong Patterns"
        titleLabel.text = session.board.map { "\($0.rule.title)" } ?? "Mahjong Patterns"
        messageLabel.text = session.message
        scoreLabel.text = "Stars \(session.starCount)  Hints \(session.hintsUsed)  Mistakes \(session.mistakes)"
        timerLabel.isHidden = session.mode == .story
        timerLabel.text = timeTextMade(seconds: session.secondsRemaining)
        timerLabel.backgroundColor = session.secondsRemaining <= 10 ? config.dangerColor : config.accentColor
        metalView.setNeedsDisplay()
    }

    private func headerAdded() {
        chapterLabel.textColor = config.accentColor
        chapterLabel.font = .systemFont(ofSize: config.bodyFontSize * 0.82, weight: .bold)
        chapterLabel.textAlignment = .center
        titleLabel.textColor = config.primaryTextColor
        titleLabel.font = .systemFont(ofSize: config.titleFontSize * 0.72, weight: .bold)
        titleLabel.textAlignment = .center
        messageLabel.textColor = config.secondaryTextColor
        messageLabel.font = .systemFont(ofSize: config.bodyFontSize, weight: .medium)
        messageLabel.numberOfLines = 2
        messageLabel.textAlignment = .center
        scoreLabel.textColor = config.secondaryTextColor
        scoreLabel.font = .systemFont(ofSize: config.bodyFontSize * 0.86, weight: .semibold)
        scoreLabel.textAlignment = .center
        timerLabel.textColor = .white
        timerLabel.font = .monospacedDigitSystemFont(ofSize: config.bodyFontSize * 1.15, weight: .heavy)
        timerLabel.textAlignment = .center
        timerLabel.layer.cornerRadius = config.cornerRadius * 0.65
        timerLabel.layer.masksToBounds = true
        timerLabel.heightAnchor.constraint(equalToConstant: config.buttonHeight * 0.68).isActive = true
        let statusStack = UIStackView(arrangedSubviews: [scoreLabel, timerLabel])
        statusStack.axis = .horizontal
        statusStack.alignment = .center
        statusStack.distribution = .fill
        statusStack.spacing = config.compactGap
        timerLabel.widthAnchor.constraint(equalToConstant: config.buttonHeight * 1.75).isActive = true
        let stack = UIStackView(arrangedSubviews: [chapterLabel, titleLabel, messageLabel, statusStack])
        stack.axis = .vertical
        stack.spacing = config.compactGap * 0.45
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stack.widthAnchor.constraint(lessThanOrEqualToConstant: config.contentMaxWidth),
            stack.leadingAnchor.constraint(greaterThanOrEqualTo: view.safeAreaLayoutGuide.leadingAnchor, constant: config.edgeInset),
            stack.trailingAnchor.constraint(lessThanOrEqualTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -config.edgeInset),
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: config.compactGap)
        ])
    }

    private func timeTextMade(seconds: TimeInterval) -> String {
        let safeSeconds = max(Int(seconds), 0)
        let minutes = safeSeconds / 60
        let remainder = safeSeconds % 60
        return String(format: "%02d:%02d", minutes, remainder)
    }

    private func footerAdded() {
        let back = buttonMade(title: "Back", action: #selector(backSelected), color: config.panelColor)
        let hint = buttonMade(title: "Hint", action: #selector(hintSelected), color: config.panelColor)
        let submit = buttonMade(title: "Submit", action: #selector(submitSelected), color: config.accentColor)
        let stack = UIStackView(arrangedSubviews: [back, hint, submit])
        stack.axis = .horizontal
        stack.distribution = .fillEqually
        stack.spacing = config.compactGap
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: config.edgeInset),
            stack.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -config.edgeInset),
            stack.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -config.edgeInset),
            stack.heightAnchor.constraint(equalToConstant: config.buttonHeight)
        ])
    }

    private func buttonMade(title: String, action: Selector, color: UIColor) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: config.bodyFontSize, weight: .bold)
        button.backgroundColor = color
        button.layer.cornerRadius = config.cornerRadius * 0.75
        button.addTarget(self, action: action, for: .touchUpInside)
        return button
    }

    @objc private func submitSelected() { delegate?.puzzleSubmitSelected(self) }
    @objc private func hintSelected() { delegate?.puzzleHintSelected(self) }
    @objc private func backSelected() { delegate?.puzzleBackSelected(self) }

    @objc private func tileInspected(_ gesture: UILongPressGestureRecognizer) {
        guard gesture.state == .began,
              let item = renderer?.tileHit(at: gesture.location(in: metalView)),
              let tile = item.tile else { return }
        delegate?.puzzleTileInspected(self, tileID: tile.id)
    }

    func metalGameView(_ view: MetalGameView, poolTileSelected tileID: UUID) { delegate?.puzzleTileSelected(self, tileID: tileID) }
    func metalGameView(_ view: MetalGameView, slotSelected index: Int) { delegate?.puzzleSlotSelected(self, index: index) }
    func metalGameView(_ view: MetalGameView, slotTileReturned tileID: UUID) { delegate?.puzzleTileReturned(self, tileID: tileID) }
    func gameRendererFailed(_ renderer: GameRenderer, error: GameError) { session.message = error.localizedDescription }
}
