import Foundation

protocol GameElement: AnyObject {
    func stateUpdated(deltaTime: TimeInterval)
    func renderItemsMade() -> [TileRenderItem]
}

final class ElementGroup: GameElement {
    private var elements: [GameElement]

    init(elements: [GameElement] = []) {
        self.elements = elements
    }

    func elementAdded(_ element: GameElement) {
        elements.append(element)
    }

    func stateUpdated(deltaTime: TimeInterval) {
        for element in elements {
            element.stateUpdated(deltaTime: deltaTime)
        }
    }

    func renderItemsMade() -> [TileRenderItem] {
        elements.flatMap { $0.renderItemsMade() }
    }
}

class ElementDecorator: GameElement {
    private let wrapped: GameElement

    init(wrapping wrapped: GameElement) {
        self.wrapped = wrapped
    }

    func stateUpdated(deltaTime: TimeInterval) {
        wrapped.stateUpdated(deltaTime: deltaTime)
    }

    func renderItemsMade() -> [TileRenderItem] {
        wrapped.renderItemsMade()
    }
}

final class GlowDecorator: ElementDecorator {
    override func stateUpdated(deltaTime: TimeInterval) {
        super.stateUpdated(deltaTime: deltaTime)
    }
}
