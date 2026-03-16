import AVFoundation

// MARK: - Menedżer Dźwięku
class SoundManager {
    static let shared = SoundManager()
    var audioPlayer: AVAudioPlayer?

    func playBackgroundMusic() {
        guard let url = Bundle.main.url(forResource: "muzyka", withExtension: "mp3") else {
            print("Nie znaleziono pliku muzyka.mp3 w projekcie!")
            return
        }

        do {
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.numberOfLoops = -1
            audioPlayer?.volume = 0.3
            audioPlayer?.play()
        } catch {
            print("Nie udało się odtworzyć muzyki: \(error.localizedDescription)")
        }
    }
}
