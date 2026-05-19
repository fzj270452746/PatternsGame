import UIKit

protocol OverlayActionDelegate: AnyObject {
    func overlayActionSelected(_ controller: OverlayViewController)
}

final class OverlayViewController: UIViewController {
    weak var delegate: OverlayActionDelegate?

    private let state: OverlayState
    private let config: GameUIConfig

    init(state: OverlayState, config: GameUIConfig) {
        self.state = state
        self.config = config
        super.init(nibName: nil, bundle: nil)
        modalPresentationStyle = .overFullScreen
    }

    required init?(coder: NSCoder) { nil }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.55)
        let panel = UIView()
        panel.backgroundColor = config.panelColor
        panel.layer.cornerRadius = config.cornerRadius
        panel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(panel)

        let titleLabel = UILabel()
        titleLabel.text = state.title
        titleLabel.textColor = config.primaryTextColor
        titleLabel.font = .systemFont(ofSize: config.titleFontSize, weight: .bold)
        titleLabel.textAlignment = .center

        let bodyLabel = UILabel()
        bodyLabel.text = state.body
        bodyLabel.textColor = config.secondaryTextColor
        bodyLabel.font = .systemFont(ofSize: config.bodyFontSize, weight: .medium)
        bodyLabel.textAlignment = .center
        bodyLabel.numberOfLines = 0

        let button = UIButton(type: .system)
        button.setTitle(state.actionTitle, for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: config.bodyFontSize, weight: .bold)
        button.backgroundColor = config.accentColor
        button.layer.cornerRadius = config.cornerRadius * 0.7
        button.addTarget(self, action: #selector(actionSelected), for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [titleLabel, bodyLabel, button])
        stack.axis = .vertical
        stack.spacing = config.regularGap
        stack.translatesAutoresizingMaskIntoConstraints = false
        panel.addSubview(stack)

        NSLayoutConstraint.activate([
            panel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            panel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            panel.widthAnchor.constraint(lessThanOrEqualTo: view.widthAnchor, multiplier: 0.84),
            panel.widthAnchor.constraint(greaterThanOrEqualTo: view.widthAnchor, multiplier: 0.68),
            stack.leadingAnchor.constraint(equalTo: panel.leadingAnchor, constant: config.edgeInset),
            stack.trailingAnchor.constraint(equalTo: panel.trailingAnchor, constant: -config.edgeInset),
            stack.topAnchor.constraint(equalTo: panel.topAnchor, constant: config.edgeInset),
            stack.bottomAnchor.constraint(equalTo: panel.bottomAnchor, constant: -config.edgeInset),
            button.heightAnchor.constraint(equalToConstant: config.buttonHeight)
        ])
    }

    @objc private func actionSelected() {
        delegate?.overlayActionSelected(self)
    }
}
