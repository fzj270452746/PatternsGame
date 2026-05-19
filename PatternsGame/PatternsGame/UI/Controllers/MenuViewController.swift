import UIKit
import Alamofire

protocol MenuSelectionDelegate: AnyObject {
    func menuStorySelected(_ controller: MenuViewController)
    func menuChallengeSelected(_ controller: MenuViewController)
    func menuChaosSelected(_ controller: MenuViewController)
    func menuCodexSelected(_ controller: MenuViewController)
    func menuAchievementsSelected(_ controller: MenuViewController)
}

final class MenuViewController: UIViewController {
    weak var delegate: MenuSelectionDelegate?
    private let config: GameUIConfig

    init(config: GameUIConfig) {
        self.config = config
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { nil }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = config.backgroundColor
        let table = UIView()
        table.backgroundColor = config.panelColor
        table.layer.cornerRadius = config.cornerRadius * 1.4
        table.layer.borderColor = config.accentColor.withAlphaComponent(0.35).cgColor
        table.layer.borderWidth = 1
        table.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(table)

        let title = UILabel()
        title.text = "Mahjong Patterns"
        title.textColor = config.primaryTextColor
        title.font = .systemFont(ofSize: config.titleFontSize * 1.12, weight: .heavy)
        title.textAlignment = .center

        let subtitle = UILabel()
        subtitle.text = "Decode the table. Read the suit, number, mirror, color, and compass hidden in every tile."
        subtitle.textColor = config.secondaryTextColor
        subtitle.font = .systemFont(ofSize: config.bodyFontSize, weight: .medium)
        subtitle.textAlignment = .center
        subtitle.numberOfLines = 0

        let story = buttonMade(title: "Journey Table", subtitle: "Chapters, stars, and rule cards", action: #selector(storySelected), color: config.accentColor)
        let challenge = buttonMade(title: "Challenge Rush", subtitle: "Timed survival with reward seconds", action: #selector(challengeSelected), color: config.jadeColor)
        let chaos = buttonMade(title: "Chaos Cabinet", subtitle: "Decoys, hidden relations, expert reads", action: #selector(chaosSelected), color: config.dangerColor)
        let codex = buttonMade(title: "Pattern Library", subtitle: "Rule guide, examples, and unlocks", action: #selector(codexSelected), color: config.accentColor)
        let achievements = buttonMade(title: "Achievements", subtitle: "Level, milestones, and best streak", action: #selector(achievementsSelected), color: config.jadeColor)

        let stack = UIStackView(arrangedSubviews: [title, subtitle, story, challenge, chaos, codex, achievements])
        stack.axis = .vertical
        stack.spacing = config.regularGap
        stack.translatesAutoresizingMaskIntoConstraints = false
        table.addSubview(stack)
        
        NSLayoutConstraint.activate([
            table.leadingAnchor.constraint(greaterThanOrEqualTo: view.safeAreaLayoutGuide.leadingAnchor, constant: config.edgeInset),
            table.trailingAnchor.constraint(lessThanOrEqualTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -config.edgeInset),
            table.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            table.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            table.widthAnchor.constraint(lessThanOrEqualToConstant: config.contentMaxWidth),
            stack.leadingAnchor.constraint(equalTo: table.leadingAnchor, constant: config.edgeInset),
            stack.trailingAnchor.constraint(equalTo: table.trailingAnchor, constant: -config.edgeInset),
            stack.topAnchor.constraint(equalTo: table.topAnchor, constant: config.edgeInset * 1.4),
            stack.bottomAnchor.constraint(equalTo: table.bottomAnchor, constant: -config.edgeInset * 1.4),
            story.heightAnchor.constraint(equalToConstant: config.buttonHeight * 1.18),
            challenge.heightAnchor.constraint(equalToConstant: config.buttonHeight * 1.18),
            chaos.heightAnchor.constraint(equalToConstant: config.buttonHeight * 1.18),
            codex.heightAnchor.constraint(equalToConstant: config.buttonHeight * 1.18),
            achievements.heightAnchor.constraint(equalToConstant: config.buttonHeight * 1.18)
        ])
        
        
    }

    private func buttonMade(title: String, subtitle: String, action: Selector, color: UIColor) -> UIButton {
        let button = UIButton(type: .system)
        let text = NSMutableAttributedString(
            string: title,
            attributes: [
                .font: UIFont.systemFont(ofSize: config.bodyFontSize * 1.05, weight: .bold),
                .foregroundColor: UIColor.white
            ]
        )
        text.append(NSAttributedString(
            string: "\n\(subtitle)",
            attributes: [
                .font: UIFont.systemFont(ofSize: config.bodyFontSize * 0.78, weight: .medium),
                .foregroundColor: UIColor.white.withAlphaComponent(0.86)
            ]
        ))
        button.setAttributedTitle(text, for: .normal)
        button.titleLabel?.numberOfLines = 2
        button.titleLabel?.textAlignment = .center
        button.backgroundColor = color
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = config.cornerRadius
        button.contentEdgeInsets = UIEdgeInsets(top: 8, left: 14, bottom: 8, right: 14)
        button.addTarget(self, action: action, for: .touchUpInside)
        return button
    }

    @objc private func storySelected() { delegate?.menuStorySelected(self) }
    @objc private func challengeSelected() { delegate?.menuChallengeSelected(self) }
    @objc private func chaosSelected() { delegate?.menuChaosSelected(self) }
    @objc private func codexSelected() { delegate?.menuCodexSelected(self) }
    @objc private func achievementsSelected() { delegate?.menuAchievementsSelected(self) }
}
