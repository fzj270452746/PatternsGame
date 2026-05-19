import Metal
import MetalKit
import UIKit

protocol TextureService: AnyObject {
    func textureLoaded(name: String, device: MTLDevice) throws -> MTLTexture
}

final class TextureAtlasService: TextureService {
    private var textures: [String: MTLTexture] = [:]

    func textureLoaded(name: String, device: MTLDevice) throws -> MTLTexture {
        if let texture = textures[name] { return texture }
        guard let image = UIImage(named: name)?.cgImage else {
            throw GameError.textureMissing(name)
        }
        let loader = MTKTextureLoader(device: device)
        let texture = try loader.newTexture(cgImage: image, options: [MTKTextureLoader.Option.SRGB: false])
        textures[name] = texture
        return texture
    }
}
