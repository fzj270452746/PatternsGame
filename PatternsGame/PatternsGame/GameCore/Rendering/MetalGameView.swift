import MetalKit
import UIKit

protocol MetalGameViewDelegate: AnyObject {
    func metalGameView(_ view: MetalGameView, poolTileSelected tileID: UUID)
    func metalGameView(_ view: MetalGameView, slotSelected index: Int)
    func metalGameView(_ view: MetalGameView, slotTileReturned tileID: UUID)
}

final class MetalGameView: MTKView {
    weak var touchDelegate: MetalGameViewDelegate?
    var renderer: GameRenderer?
    private var touchStartItem: TileRenderItem?
    private var touchStartPoint: CGPoint = .zero
    private let dragThreshold: CGFloat = 12

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let point = touches.first?.location(in: self) else { return }
        touchStartPoint = point
        touchStartItem = renderer?.tileHit(at: point)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let point = touches.first?.location(in: self) else { return }
        let endItem = renderer?.tileHit(at: point)
        let startItem = touchStartItem
        touchStartItem = nil
        let distance = hypot(point.x - touchStartPoint.x, point.y - touchStartPoint.y)
        if distance >= dragThreshold, let startItem, let tile = startItem.tile {
            switch endItem?.zone {
            case .slot:
                touchDelegate?.metalGameView(self, poolTileSelected: tile.id)
                touchDelegate?.metalGameView(self, slotSelected: endItem?.index ?? startItem.index)
            case .pool where startItem.zone == .slot:
                touchDelegate?.metalGameView(self, slotTileReturned: tile.id)
            default:
                break
            }
            return
        }
        guard let item = endItem else { return }
        switch item.zone {
        case .pool:
            if let tile = item.tile { touchDelegate?.metalGameView(self, poolTileSelected: tile.id) }
        case .slot:
            if let tile = item.tile {
                touchDelegate?.metalGameView(self, slotTileReturned: tile.id)
            } else {
                touchDelegate?.metalGameView(self, slotSelected: item.index)
            }
        }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        touchStartItem = nil
    }
}
