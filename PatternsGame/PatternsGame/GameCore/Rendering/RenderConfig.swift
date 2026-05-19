import CoreGraphics
import Foundation

struct RenderConfig {
    let backgroundTop: SIMD4<Float>
    let backgroundBottom: SIMD4<Float>
    let tileColor: SIMD4<Float>
    let slotColor: SIMD4<Float>
    let selectedColor: SIMD4<Float>
    let wrongColor: SIMD4<Float>
    let lockedColor: SIMD4<Float>
    let shadowColor: SIMD4<Float>
    let tableColor: SIMD4<Float>
    let slotColumnsPhone: Int
    let slotColumnsPad: Int
    let columnsPhone: Int
    let columnsPad: Int
    let outerInsetRatio: CGFloat
    let maxBoardWidth: CGFloat
    let tileAspect: CGFloat
    let slotTopRatio: CGFloat
    let poolTopRatio: CGFloat
    let gapRatio: CGFloat

    static func standard() -> RenderConfig {
        RenderConfig(
            backgroundTop: SIMD4<Float>(0.02, 0.08, 0.06, 1),
            backgroundBottom: SIMD4<Float>(0.05, 0.16, 0.12, 1),
            tileColor: SIMD4<Float>(0.96, 0.89, 0.75, 1),
            slotColor: SIMD4<Float>(0.09, 0.18, 0.15, 1),
            selectedColor: SIMD4<Float>(1.0, 0.72, 0.22, 1),
            wrongColor: SIMD4<Float>(0.86, 0.18, 0.16, 1),
            lockedColor: SIMD4<Float>(0.24, 0.74, 0.48, 1),
            shadowColor: SIMD4<Float>(0.0, 0.0, 0.0, 0.34),
            tableColor: SIMD4<Float>(0.04, 0.13, 0.1, 1),
            slotColumnsPhone: 5,
            slotColumnsPad: 5,
            columnsPhone: 4,
            columnsPad: 6,
            outerInsetRatio: 0.055,
            maxBoardWidth: 430,
            tileAspect: 1.38,
            slotTopRatio: 0.12,
            poolTopRatio: 0.52,
            gapRatio: 0.025
        )
    }
}

struct TileRenderItem {
    let tile: MahjongTile?
    let frame: CGRect
    let zone: TileZone
    let index: Int
    let state: TileRenderState
}

enum TileZone {
    case slot
    case pool
}

enum TileRenderState {
    case normal
    case selected
    case wrong
    case locked
}

struct TileVertex {
    let position: SIMD2<Float>
    let textureCoordinate: SIMD2<Float>
}
