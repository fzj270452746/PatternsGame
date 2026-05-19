import UIKit

protocol LevelSelectionDelegate: AnyObject {
    func levelSelected(_ controller: LevelSelectViewController, level: Int)
    func levelSelectionBackSelected(_ controller: LevelSelectViewController)
}

final class LevelSelectViewController: UIViewController {
    weak var delegate: LevelSelectionDelegate?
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

        let content = UIStackView()
        content.axis = .vertical
        content.spacing = config.regularGap
        content.translatesAutoresizingMaskIntoConstraints = false
        scroll.addSubview(content)

        let title = labelMade(text: "Journey Map", size: config.titleFontSize, weight: .heavy, color: config.primaryTextColor)
        title.textAlignment = .center
        content.addArrangedSubview(title)

        let subtitle = labelMade(text: "Six cabinets of Mahjong logic. Unlock rule cards by solving chapter tables.", size: config.bodyFontSize, weight: .medium, color: config.secondaryTextColor)
        subtitle.textAlignment = .center
        subtitle.numberOfLines = 0
        content.addArrangedSubview(subtitle)

        JourneyChapter.chaptersMade().forEach { content.addArrangedSubview(chapterViewMade($0)) }

        let back = UIButton(type: .system)
        back.setTitle("Back To Title Table", for: .normal)
        back.setTitleColor(config.primaryTextColor, for: .normal)
        back.titleLabel?.font = .systemFont(ofSize: config.bodyFontSize, weight: .bold)
        back.addTarget(self, action: #selector(backSelected), for: .touchUpInside)
        content.addArrangedSubview(back)

        NSLayoutConstraint.activate([
            scroll.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            scroll.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scroll.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            content.leadingAnchor.constraint(equalTo: scroll.contentLayoutGuide.leadingAnchor, constant: config.edgeInset),
            content.trailingAnchor.constraint(equalTo: scroll.contentLayoutGuide.trailingAnchor, constant: -config.edgeInset),
            content.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor, constant: config.edgeInset),
            content.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor, constant: -config.edgeInset),
            content.widthAnchor.constraint(equalTo: scroll.frameLayoutGuide.widthAnchor, constant: -config.edgeInset * 2),
            content.widthAnchor.constraint(lessThanOrEqualToConstant: config.contentMaxWidth)
        ])
    }

    private func chapterViewMade(_ chapter: JourneyChapter) -> UIView {
        let panel = UIStackView()
        panel.axis = .vertical
        panel.spacing = config.compactGap
        panel.backgroundColor = config.panelColor
        panel.layer.cornerRadius = config.cornerRadius
        panel.layer.borderColor = config.jadeColor.withAlphaComponent(0.28).cgColor
        panel.layer.borderWidth = 1
        panel.layoutMargins = UIEdgeInsets(top: config.regularGap, left: config.regularGap, bottom: config.regularGap, right: config.regularGap)
        panel.isLayoutMarginsRelativeArrangement = true

        let title = labelMade(text: "Chapter \(chapter.id): \(chapter.title)", size: config.bodyFontSize * 1.1, weight: .bold, color: config.primaryTextColor)
        let subtitle = labelMade(text: chapter.subtitle, size: config.bodyFontSize * 0.9, weight: .medium, color: config.secondaryTextColor)
        panel.addArrangedSubview(title)
        panel.addArrangedSubview(subtitle)

        let grid = UIStackView()
        grid.axis = .vertical
        grid.spacing = config.compactGap
        let levels = Array(chapter.levelRange)
        for row in stride(from: 0, to: levels.count, by: 5) {
            let rowStack = UIStackView()
            rowStack.axis = .horizontal
            rowStack.distribution = .fillEqually
            rowStack.spacing = config.compactGap
            levels[row..<min(row + 5, levels.count)].forEach { rowStack.addArrangedSubview(levelButtonMade(level: $0)) }
            grid.addArrangedSubview(rowStack)
        }
        panel.addArrangedSubview(grid)
        return panel
    }

    private func levelButtonMade(level: Int) -> UIButton {
        let button = UIButton(type: .system)
        let stars = session.progress.starsByLevel[level] ?? 0
        let locked = level > session.progress.unlockedLevel
        button.setTitle(locked ? "Seal" : "\(level)  \(String(repeating: "★", count: stars))", for: .normal)
        button.setTitleColor(locked ? config.secondaryTextColor : .white, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: config.bodyFontSize * 0.9, weight: .bold)
        button.backgroundColor = locked ? config.panelColor.withAlphaComponent(0.45) : config.jadeColor
        button.layer.cornerRadius = config.cornerRadius * 0.7
        button.layer.borderColor = locked ? config.secondaryTextColor.withAlphaComponent(0.25).cgColor : config.accentColor.withAlphaComponent(0.3).cgColor
        button.layer.borderWidth = 1
        button.heightAnchor.constraint(equalToConstant: config.buttonHeight * 0.86).isActive = true
        button.tag = level
        button.addTarget(self, action: #selector(levelButtonSelected(_:)), for: .touchUpInside)
        return button
    }

    private func labelMade(text: String, size: CGFloat, weight: UIFont.Weight, color: UIColor) -> UILabel {
        let label = UILabel()
        label.text = text
        label.textColor = color
        label.font = .systemFont(ofSize: size, weight: weight)
        label.numberOfLines = 0
        return label
    }

    @objc private func levelButtonSelected(_ sender: UIButton) {
        delegate?.levelSelected(self, level: sender.tag)
    }

    @objc private func backSelected() {
        delegate?.levelSelectionBackSelected(self)
    }
}
