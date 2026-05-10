import AVFoundation
import Combine
import Foundation


/// Meditation ambience: loops bundled underwater / bubbles / wave layers when present,
/// otherwise falls back to a soft procedural tone.
final class MeditationAmbientAudioController: ObservableObject {
    private var players: [AVAudioPlayer] = []
    private var engine: AVAudioEngine?
    private let phaseLock = NSLock()
    private var phase: Double = 0

    /// Base names (without extension) for files you add to the app bundle, e.g. `reef_ambient_underwater.m4a`.
    private static let layeredLoopResources: [(name: String, volume: Float)] = [
        ("reef_ambient_underwater", 0.55),
        ("reef_ambient_bubbles", 0.38),
        ("reef_ambient_waves", 0.28)
    ]

    func start() {
        stop()
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try session.setActive(true)
        } catch {
            return
        }

        if startBundledLoopsIfAvailable() {
            return
        }
        startProceduralDrone()
    }

    func stop() {
        for p in players {
            p.stop()
        }
        players.removeAll()

        engine?.stop()
        engine = nil
        phaseLock.lock()
        phase = 0
        phaseLock.unlock()
    }

    private func startBundledLoopsIfAvailable() -> Bool {
        var loaded: [AVAudioPlayer] = []
        for item in Self.layeredLoopResources {
            guard let url = Bundle.main.url(forResource: item.name, withExtension: "m4a")
                    ?? Bundle.main.url(forResource: item.name, withExtension: "mp3")
                    ?? Bundle.main.url(forResource: item.name, withExtension: "caf")
            else {
                continue
            }
            do {
                let p = try AVAudioPlayer(contentsOf: url)
                p.numberOfLoops = -1
                p.volume = item.volume
                p.prepareToPlay()
                loaded.append(p)
            } catch {
                continue
            }
        }
        guard !loaded.isEmpty else { return false }
        for p in loaded {
            p.play()
        }
        players = loaded
        return true
    }

    private func startProceduralDrone() {
        let engine = AVAudioEngine()
        let mixer = engine.mainMixerNode
        let format = mixer.outputFormat(forBus: 0)
        let sampleRate = format.sampleRate
        let node = AVAudioSourceNode(format: format) { [weak self] _, _, frameCount, audioBufferList -> OSStatus in
            guard let self else { return noErr }
            let frames = Int(frameCount)
            let abl = UnsafeMutableAudioBufferListPointer(audioBufferList)

            self.phaseLock.lock()
            var p = self.phase
            self.phaseLock.unlock()

            let freq = 112.0
            let amp: Float = 0.055
            for frame in 0 ..< frames {
                let sample = Float(sin(p)) * amp
                p += 2 * Double.pi * freq / sampleRate
                if p > Double.pi * 200_000 { p = 0 }

                for buffer in abl {
                    guard let raw = buffer.mData?.assumingMemoryBound(to: Float.self) else { continue }
                    let nc = Int(buffer.mNumberChannels)
                    if nc <= 1 {
                        raw[frame] = sample
                    } else {
                        for c in 0 ..< nc {
                            raw[frame * nc + c] = sample
                        }
                    }
                }
            }

            self.phaseLock.lock()
            self.phase = p
            self.phaseLock.unlock()
            return noErr
        }

        engine.attach(node)
        engine.connect(node, to: mixer, format: format)
        mixer.outputVolume = 0.85

        do {
            try engine.start()
            self.engine = engine
        } catch {
            self.engine = nil
        }
    }
}
