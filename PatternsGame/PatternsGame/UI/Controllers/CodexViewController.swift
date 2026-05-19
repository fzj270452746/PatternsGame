import UIKit

protocol CodexActionDelegate: AnyObject {
    func codexBackSelected(_ controller: CodexViewController)
}

final class CodexViewController: UIViewController {
    weak var delegate: CodexActionDelegate?
    private let session: GameSession
    private let config: GameUIConfig

    init(session: GameSession, config: GameUIConfig) {
        self.session = session
        self.config = config
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { nil }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = config.backgroundColor

        let scroll = UIScrollView()
        scroll.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scroll)

        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = config.regularGap
        stack.translatesAutoresizingMaskIntoConstraints = false
        scroll.addSubview(stack)

        let title = labelMade(text: "Pattern Library", size: config.titleFontSize, weight: .heavy, color: config.primaryTextColor)
        title.textAlignment = .center
        stack.addArrangedSubview(title)
        stack.addArrangedSubview(introMade())

        PatternRule.allCases.forEach { stack.addArrangedSubview(cardMade(rule: $0)) }

        let back = UIButton(type: .system)
        back.setTitle("Back", for: .normal)
        back.setTitleColor(config.primaryTextColor, for: .normal)
        back.titleLabel?.font = .systemFont(ofSize: config.bodyFontSize, weight: .bold)
        back.addTarget(self, action: #selector(backSelected), for: .touchUpInside)
        stack.addArrangedSubview(back)

        NSLayoutConstraint.activate([
            scroll.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            scroll.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scroll.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            stack.leadingAnchor.constraint(equalTo: scroll.contentLayoutGuide.leadingAnchor, constant: config.edgeInset),
            stack.trailingAnchor.constraint(equalTo: scroll.contentLayoutGuide.trailingAnchor, constant: -config.edgeInset),
            stack.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor, constant: config.edgeInset),
            stack.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor, constant: -config.edgeInset),
            stack.widthAnchor.constraint(equalTo: scroll.frameLayoutGuide.widthAnchor, constant: -config.edgeInset * 2),
            stack.widthAnchor.constraint(lessThanOrEqualToConstant: config.contentMaxWidth)
        ])
    }

    private func introMade() -> UIView {
        let panel = UIStackView()
        panel.axis = .vertical
        panel.spacing = config.compactGap * 0.6
        panel.backgroundColor = config.panelColor
        panel.layer.cornerRadius = config.cornerRadius
        panel.layer.borderColor = config.accentColor.withAlphaComponent(0.3).cgColor
        panel.layer.borderWidth = 1
        panel.layoutMargins = UIEdgeInsets(top: config.regularGap, left: config.regularGap, bottom: config.regularGap, right: config.regularGap)
        panel.isLayoutMarginsRelativeArrangement = true
        panel.addArrangedSubview(labelMade(text: "This is your rule guide.", size: config.bodyFontSize * 1.02, weight: .bold, color: config.primaryTextColor))
        panel.addArrangedSubview(labelMade(text: "Each card explains one Mahjong pattern used by puzzles. Solving Journey and Rush tables unlocks the full notes.", size: config.bodyFontSize * 0.9, weight: .medium, color: config.secondaryTextColor))
        return panel
    }

    private func cardMade(rule: PatternRule) -> UIView {
        let unlocked = session.progress.ruleUnlocked(rule)
        let panel = UIStackView()
        panel.axis = .vertical
        panel.spacing = config.compactGap * 0.7
        panel.backgroundColor = unlocked ? config.panelColor : config.panelColor.withAlphaComponent(0.45)
        panel.layer.cornerRadius = config.cornerRadius
        panel.layer.borderColor = (unlocked ? config.accentColor : config.secondaryTextColor).withAlphaComponent(0.25).cgColor
        panel.layer.borderWidth = 1
        panel.layoutMargins = UIEdgeInsets(top: config.regularGap, left: config.regularGap, bottom: config.regularGap, right: config.regularGap)
        panel.isLayoutMarginsRelativeArrangement = true

        panel.addArrangedSubview(labelMade(text: unlocked ? rule.title : "Locked · \(rule.title)", size: config.bodyFontSize * 1.08, weight: .bold, color: config.primaryTextColor))
        panel.addArrangedSubview(labelMade(text: unlocked ? rule.codexText : rule.lockedCodexText, size: config.bodyFontSize * 0.92, weight: .medium, color: config.secondaryTextColor))
        return panel
    }

    private func labelMade(text: String, size: CGFloat, weight: UIFont.Weight, color: UIColor) -> UILabel {
        let label = UILabel()
        label.text = text
        label.textColor = color
        label.font = .systemFont(ofSize: size, weight: weight)
        label.numberOfLines = 0
        return label
    }

    @objc private func backSelected() {
        delegate?.codexBackSelected(self)
    }
}

private extension PatternRule {
    var lockedCodexText: String {
        "Unlock path: \(chapterHint). Preview: \(previewText)"
    }

    var chapterHint: String {
        switch self {
        case .consecutive, .suitRotation, .odd, .even:
            "Journey Chapter 1 or early Rush clears."
        case .dragonCycle, .windCompass, .mirror:
            "Journey Chapter 2 or mid Rush clears."
        case .arithmetic, .hiddenIncrement, .brokenSet, .dualRule:
            "Journey Chapter 3, Chaos Cabinet, or expert Rush clears."
        }
    }

    var previewText: String {
        switch self {
        case .consecutive: "Read number order inside one suit."
        case .suitRotation: "Watch the suit change while value holds."
        case .mirror: "Find the reflected half of the row."
        case .odd: "Filter the odd-numbered tiles."
        case .even: "Filter the even-numbered tiles."
        case .dragonCycle: "Follow red, green, and white dragons."
        case .windCompass: "Follow east, south, west, and north."
        case .arithmetic: "Look for growing gaps."
        case .hiddenIncrement: "Infer the missing step."
        case .brokenSet: "Separate the real set from decoys."
        case .dualRule: "Track two rules at once."
        }
    }
}
