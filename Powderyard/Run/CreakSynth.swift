import AVFoundation
import Foundation

/// Short synthesized creak. No file, no network, no camera.
@MainActor
enum CreakSynth {
    private static let engine = AVAudioEngine()
    private static let player = AVAudioPlayerNode()
    private static var format: AVAudioFormat?
    private static var ready = false

    static func play() {
        if ProcessInfo.processInfo.environment["GF_SILENT_QA"] == "1" { return }
        prepare()
        guard ready, let format else { return }
        let frames = AVAudioFrameCount(format.sampleRate * 0.12)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frames) else { return }
        buffer.frameLength = frames
        guard let samples = buffer.floatChannelData?[0] else { return }
        let count = Int(frames)
        let rate = Float(format.sampleRate)
        for index in 0..<count {
            let time = Float(index) / rate
            let envelope = max(0, 1 - time / 0.12)
            let frequency = 220 - 140 * (time / 0.12)
            samples[index] = sin(2 * .pi * frequency * time) * envelope * 0.2
        }
        if engine.isRunning == false {
            do {
                try engine.start()
            } catch {
                return
            }
        }
        player.scheduleBuffer(buffer, at: nil, options: .interrupts, completionHandler: nil)
        player.play()
    }

    private static func prepare() {
        guard !ready else { return }
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.ambient, options: [.mixWithOthers])
            try session.setActive(true)
        } catch {
            return
        }
        guard let audioFormat = AVAudioFormat(standardFormatWithSampleRate: 22_050, channels: 1) else { return }
        format = audioFormat
        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: audioFormat)
        ready = true
    }
}
