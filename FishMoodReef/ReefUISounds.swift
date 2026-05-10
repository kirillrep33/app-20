import AVFoundation
import Foundation


/// Короткий UI-звук нажатия. Ожидается файл в бандле: `button` + `.m4a` / `.mp3` / `.caf`.
///
/// Звук воспроизводится через `AVAudioPlayer`, потому что `AudioServicesCreateSystemSoundID`
/// не принимает сжатые форматы вроде MP3 — только короткий PCM в caf/aiff/wav.
final class ReefUISounds {
    static let shared = ReefUISounds()

    private var buttonPlayer: AVAudioPlayer?
    private(set) var hasButtonSound = false

    private init() {}

    func prepareButtonSoundIfNeeded() {
        guard buttonPlayer == nil else { return }
        guard let url = Bundle.main.url(forResource: "button", withExtension: "m4a")
                ?? Bundle.main.url(forResource: "button", withExtension: "mp3")
                ?? Bundle.main.url(forResource: "button", withExtension: "caf")
        else {
            hasButtonSound = false
            return
        }
        do {
            let player = try AVAudioPlayer(contentsOf: url)
            player.numberOfLoops = 0
            player.volume = 1
            player.prepareToPlay()
            buttonPlayer = player
            hasButtonSound = true
        } catch {
            buttonPlayer = nil
            hasButtonSound = false
        }
    }

    func playButtonTap() {
        if buttonPlayer == nil {
            prepareButtonSoundIfNeeded()
        }
        guard let player = buttonPlayer, hasButtonSound else { return }
        player.stop()
        player.currentTime = 0
        player.play()
    }
}
