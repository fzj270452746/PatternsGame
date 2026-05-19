import UIKit

protocol AchievementsActionDelegate: AnyObject {
    func achievementsBackSelected(_ controller: AchievementsViewController)
}

final class AchievementsViewController: UIViewController {
    weak var delegate: AchievementsActionDelegate?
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

        let title = labelMade(text: "Achievements", size: config.titleFontSize, weight: .heavy, color: config.primaryTextColor)
        title.textAlignment = .center
        stack.addArrangedSubview(title)
        stack.addArrangedSubview(summaryMade())
        session.progress.achievementStates.forEach { stack.addArrangedSubview(cardMade(state: $0)) }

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

    private func summaryMade() -> UIView {
        let progress = session.progress
        let text = "Level \(progress.playerLevel) · XP \(progress.experience) · Stars \(progress.totalStars) · Best Rush \(progress.bestChallengeStreak)"
        return panelMade(title: "Player Growth", body: text, unlocked: true)
    }

    private func cardMade(state: AchievementState) -> UIView {
        panelMade(title: state.unlocked ? state.kind.title : "Locked · \(state.progressText)", body: state.kind.body, unlocked: state.unlocked)
    }

    private func panelMade(title: String, body: String, unlocked: Bool) -> UIView {
        let panel = UIStackView()
        panel.axis = .vertical
        panel.spacing = config.compactGap * 0.7
        panel.backgroundColor = unlocked ? config.panelColor : config.panelColor.withAlphaComponent(0.45)
        panel.layer.cornerRadius = config.cornerRadius
        panel.layer.borderColor = (unlocked ? config.accentColor : config.secondaryTextColor).withAlphaComponent(0.28).cgColor
        panel.layer.borderWidth = 1
        panel.layoutMargins = UIEdgeInsets(top: config.regularGap, left: config.regularGap, bottom: config.regularGap, right: config.regularGap)
        panel.isLayoutMarginsRelativeArrangement = true
        panel.addArrangedSubview(labelMade(text: title, size: config.bodyFontSize * 1.08, weight: .bold, color: config.primaryTextColor))
        panel.addArrangedSubview(labelMade(text: body, size: config.bodyFontSize * 0.92, weight: .medium, color: config.secondaryTextColor))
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
        delegate?.achievementsBackSelected(self)
    }
}
