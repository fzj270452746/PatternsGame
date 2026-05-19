import AVFoundation
import Foundation

protocol AudioService: AnyObject {
    func engineStarted() throws
    func soundPlayed(_ sound: AudioSound) throws
}

enum AudioSound: String {
    case select
    case place
    case success
    case failure
    case hint
    case navigation
}

final class AudioPlayerService: AudioService {
    private let engine = AVAudioEngine()
    private let mixer = AVAudioMixerNode()
    private let sampleRate: Double = 44_100
    private let duration: Double = 0.11

    init() {
        engine.attach(mixer)
        engine.connect(mixer, to: engine.mainMixerNode, format: nil)
    }

    func engineStarted() throws {
        if engine.isRunning == false {
            try engine.start()
        }
    }

    func soundPlayed(_ sound: AudioSound) throws {
        try engineStarted()
        guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1) else {
            throw GameError.puzzleInvalid("Audio format unavailable")
        }
        let frameCount = AVAudioFrameCount(sampleRate * duration)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else {
            throw GameError.puzzleInvalid("Audio buffer unavailable")
        }
        buffer.frameLength = frameCount
        let frequency = frequencyValue(for: sound)
        let amplitude: Float = 0.18
        let pointer = buffer.floatChannelData?[0]
        for frame in 0..<Int(frameCount) {
            let t = Double(frame) / sampleRate
            let fade = Float(1.0 - t / duration)
            pointer?[frame] = sin(Float(2.0 * Double.pi * frequency * t)) * amplitude * fade
        }
        let player = AVAudioPlayerNode()
        engine.attach(player)
        engine.connect(player, to: mixer, format: format)
        player.scheduleBuffer(buffer, at: nil, options: []) { [engine] in
            Task { @MainActor in
                engine.detach(player)
            }
        }
        player.play()
    }

    private func frequencyValue(for sound: AudioSound) -> Double {
        switch sound {
        case .select: 392
        case .place: 494
        case .success: 784
        case .failure: 196
        case .hint: 659
        case .navigation: 330
        }
    }
}
