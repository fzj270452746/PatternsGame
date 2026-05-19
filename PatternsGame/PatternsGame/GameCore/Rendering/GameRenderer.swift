import Metal
import MetalKit
import UIKit

protocol GameRendererDelegate: AnyObject {
    func gameRendererFailed(_ renderer: GameRenderer, error: GameError)
}

final class GameRenderer: NSObject, MTKViewDelegate {
    weak var delegate: GameRendererDelegate?

    private let session: GameSession
    private let textureService: TextureService
    private let config: RenderConfig
    private let device: MTLDevice
    private let commandQueue: MTLCommandQueue
    private let pipelineState: MTLRenderPipelineState
    private let samplerState: MTLSamplerState
    private var items: [TileRenderItem] = []

    init(view: MTKView, session: GameSession, textureService: TextureService, config: RenderConfig) throws {
        guard let device = MTLCreateSystemDefaultDevice() else { throw GameError.metalUnavailable }
        guard let queue = device.makeCommandQueue() else { throw GameError.metalUnavailable }
        guard let library = device.makeDefaultLibrary() else { throw GameError.shaderLibraryMissing }
        let descriptor = MTLRenderPipelineDescriptor()
        descriptor.vertexFunction = library.makeFunction(name: "tileVertexShader")
        descriptor.fragmentFunction = library.makeFunction(name: "tileFragmentShader")
        descriptor.colorAttachments[0].pixelFormat = view.colorPixelFormat
        let vertexDescriptor = MTLVertexDescriptor()
        vertexDescriptor.attributes[0].format = .float2
        vertexDescriptor.attributes[0].offset = 0
        vertexDescriptor.attributes[0].bufferIndex = 0
        vertexDescriptor.attributes[1].format = .float2
        vertexDescriptor.attributes[1].offset = MemoryLayout<SIMD2<Float>>.stride
        vertexDescriptor.attributes[1].bufferIndex = 0
        vertexDescriptor.layouts[0].stride = MemoryLayout<TileVertex>.stride
        descriptor.vertexDescriptor = vertexDescriptor
        pipelineState = try device.makeRenderPipelineState(descriptor: descriptor)
        let samplerDescriptor = MTLSamplerDescriptor()
        samplerDescriptor.minFilter = .linear
        samplerDescriptor.magFilter = .linear
        samplerState = device.makeSamplerState(descriptor: samplerDescriptor)!
        self.session = session
        self.textureService = textureService
        self.config = config
        self.device = device
        self.commandQueue = queue
        super.init()
        view.device = device
        view.delegate = self
        view.framebufferOnly = false
        view.clearColor = MTLClearColor(red: Double(config.backgroundTop.x), green: Double(config.backgroundTop.y), blue: Double(config.backgroundTop.z), alpha: Double(config.backgroundTop.w))
    }

    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

    func draw(in view: MTKView) {
        guard let drawable = view.currentDrawable,
              let descriptor = view.currentRenderPassDescriptor,
              let commandBuffer = commandQueue.makeCommandBuffer(),
              let encoder = commandBuffer.makeRenderCommandEncoder(descriptor: descriptor) else { return }
        items = layoutItems(in: view.bounds)
        encoder.setRenderPipelineState(pipelineState)
        encoder.setFragmentSamplerState(samplerState, index: 0)
        tableRendered(in: view.bounds, encoder: encoder)
        for item in items {
            shadowRendered(item, in: view.bounds, encoder: encoder)
        }
        for item in items {
            do {
                try itemRendered(item, in: view.bounds, encoder: encoder)
            } catch let error as GameError {
                delegate?.gameRendererFailed(self, error: error)
            } catch {
                delegate?.gameRendererFailed(self, error: .puzzleInvalid("Render failed"))
            }
        }
        encoder.endEncoding()
        commandBuffer.present(drawable)
        commandBuffer.commit()
    }

    func tileHit(at point: CGPoint) -> TileRenderItem? {
        items.reversed().first { $0.frame.contains(point) }
    }

    private func itemRendered(_ item: TileRenderItem, in bounds: CGRect, encoder: MTLRenderCommandEncoder) throws {
        let vertices = verticesMade(frame: item.frame, bounds: bounds)
        guard let buffer = device.makeBuffer(bytes: vertices, length: MemoryLayout<TileVertex>.stride * vertices.count) else { return }
        var tint = tintMade(item.state, filled: item.tile != nil)
        encoder.setVertexBuffer(buffer, offset: 0, index: 0)
        encoder.setFragmentBytes(&tint, length: MemoryLayout<SIMD4<Float>>.stride, index: 0)
        if let tile = item.tile {
            let texture = try textureService.textureLoaded(name: tile.assetName, device: device)
            encoder.setFragmentTexture(texture, index: 0)
        } else {
            encoder.setFragmentTexture(nil, index: 0)
        }
        encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: vertices.count)
    }

    private func tableRendered(in bounds: CGRect, encoder: MTLRenderCommandEncoder) {
        let boardWidth = min(bounds.width * 0.94, config.maxBoardWidth)
        let frame = CGRect(x: (bounds.width - boardWidth) * 0.5, y: bounds.height * 0.04, width: boardWidth, height: bounds.height * 0.9)
        flatRectRendered(frame: frame, tint: config.tableColor, bounds: bounds, encoder: encoder)
    }

    private func shadowRendered(_ item: TileRenderItem, in bounds: CGRect, encoder: MTLRenderCommandEncoder) {
        let lift: CGFloat = item.state == .selected ? 7 : 4
        let frame = item.frame.offsetBy(dx: 0, dy: lift).insetBy(dx: -2, dy: -1)
        flatRectRendered(frame: frame, tint: config.shadowColor, bounds: bounds, encoder: encoder)
    }

    private func flatRectRendered(frame: CGRect, tint: SIMD4<Float>, bounds: CGRect, encoder: MTLRenderCommandEncoder) {
        let vertices = verticesMade(frame: frame, bounds: bounds)
        guard let buffer = device.makeBuffer(bytes: vertices, length: MemoryLayout<TileVertex>.stride * vertices.count) else { return }
        var mutableTint = tint
        encoder.setVertexBuffer(buffer, offset: 0, index: 0)
        encoder.setFragmentBytes(&mutableTint, length: MemoryLayout<SIMD4<Float>>.stride, index: 0)
        encoder.setFragmentTexture(nil, index: 0)
        encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: vertices.count)
    }

    private func verticesMade(frame: CGRect, bounds: CGRect) -> [TileVertex] {
        let minX = Float((frame.minX / bounds.width) * 2 - 1)
        let maxX = Float((frame.maxX / bounds.width) * 2 - 1)
        let minY = Float(1 - (frame.minY / bounds.height) * 2)
        let maxY = Float(1 - (frame.maxY / bounds.height) * 2)
        return [
            TileVertex(position: SIMD2<Float>(minX, maxY), textureCoordinate: SIMD2<Float>(0, 1)),
            TileVertex(position: SIMD2<Float>(maxX, maxY), textureCoordinate: SIMD2<Float>(1, 1)),
            TileVertex(position: SIMD2<Float>(minX, minY), textureCoordinate: SIMD2<Float>(0, 0)),
            TileVertex(position: SIMD2<Float>(maxX, maxY), textureCoordinate: SIMD2<Float>(1, 1)),
            TileVertex(position: SIMD2<Float>(maxX, minY), textureCoordinate: SIMD2<Float>(1, 0)),
            TileVertex(position: SIMD2<Float>(minX, minY), textureCoordinate: SIMD2<Float>(0, 0))
        ]
    }

    private func tintMade(_ state: TileRenderState, filled: Bool) -> SIMD4<Float> {
        switch state {
        case .normal: filled ? config.tileColor : config.slotColor
        case .selected: config.selectedColor
        case .wrong: config.wrongColor
        case .locked: config.lockedColor
        }
    }

    private func layoutItems(in bounds: CGRect) -> [TileRenderItem] {
        guard let board = session.board else { return [] }
        let boardWidth = min(bounds.width, config.maxBoardWidth)
        let boardX = (bounds.width - boardWidth) * 0.5
        let wideLayout = boardWidth > bounds.height * 0.7
        let slotColumns = wideLayout ? config.slotColumnsPad : config.slotColumnsPhone
        let basePoolColumns = wideLayout ? config.columnsPad : config.columnsPhone
        let poolColumns = max(basePoolColumns, Int(ceil(Double(board.pool.count) / 2.0)))
        let inset = boardWidth * config.outerInsetRatio
        let gap = boardWidth * config.gapRatio
        let slotWidth = (boardWidth - inset * 2 - gap * CGFloat(slotColumns - 1)) / CGFloat(slotColumns)
        let slotHeight = slotWidth * config.tileAspect
        let poolWidth = (boardWidth - inset * 2 - gap * CGFloat(poolColumns - 1)) / CGFloat(poolColumns)
        let poolHeight = poolWidth * config.tileAspect
        var result: [TileRenderItem] = []
        for index in board.slots.indices {
            let frame = gridFrame(index: index, columns: slotColumns, width: slotWidth, height: slotHeight, gap: gap, x: boardX + inset, y: bounds.height * config.slotTopRatio)
            let selected = board.slots[index]?.id == session.selectedTileID
            let state: TileRenderState = board.lockedIndexes.contains(index) ? .locked : board.wrongIndexes.contains(index) ? .wrong : selected ? .selected : .normal
            result.append(TileRenderItem(tile: board.slots[index], frame: frame, zone: .slot, index: index, state: state))
        }
        for index in board.pool.indices {
            let tile = board.pool[index]
            let frame = gridFrame(index: index, columns: poolColumns, width: poolWidth, height: poolHeight, gap: gap, x: boardX + inset, y: bounds.height * config.poolTopRatio)
            let state: TileRenderState = session.selectedTileID == tile.id ? .selected : .normal
            result.append(TileRenderItem(tile: tile, frame: frame, zone: .pool, index: index, state: state))
        }
        return result
    }

    private func gridFrame(index: Int, columns: Int, width: CGFloat, height: CGFloat, gap: CGFloat, x: CGFloat, y: CGFloat) -> CGRect {
        let column = index % columns
        let row = index / columns
        return CGRect(x: x + CGFloat(column) * (width + gap), y: y + CGFloat(row) * (height + gap), width: width, height: height)
    }
}
