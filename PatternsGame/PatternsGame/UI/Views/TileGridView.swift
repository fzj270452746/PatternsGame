import UIKit

final class TileGridView: UIView {
    private let config: GameUIConfig

    init(config: GameUIConfig) {
        self.config = config
        super.init(frame: .zero)
        backgroundColor = .clear
        isUserInteractionEnabled = false
    }

    required init?(coder: NSCoder) { nil }

    override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else { return }
        context.setStrokeColor(config.accentColor.withAlphaComponent(0.25).cgColor)
        context.setLineWidth(1)
        let gap = config.regularGap
        var y = rect.minY + gap
        while y < rect.maxY {
            context.move(to: CGPoint(x: rect.minX, y: y))
            context.addLine(to: CGPoint(x: rect.maxX, y: y))
            y += gap
        }
        context.strokePath()
    }
}
