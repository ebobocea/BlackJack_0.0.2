import AVFoundation

enum SoundEffect: String, CaseIterable {
    case card, chip, win

    /// The sound that fits a change on the table, if any.
    static func between(_ old: BlackjackGame, _ new: BlackjackGame) -> SoundEffect? {
        if new.phase == .settled && old.phase != .settled { return new.lastNet > 0 ? .win : nil }
        if new.cardsOnTable > old.cardsOnTable { return .card }
        if old.phase == .dealerTurn && old.isHoleCardHidden && !new.isHoleCardHidden { return .card }
        if new.phase == .betting && new.bet > old.bet { return .chip }
        return nil
    }

    var url: URL? { Bundle.main.url(forResource: rawValue, withExtension: "wav") }
}

@MainActor
final class SoundPlayer {
    private var players: [SoundEffect: AVAudioPlayer] = [:]

    init() {
        // Ambient follows the phone's silent mode and doesn't stop other audio.
        try? AVAudioSession.sharedInstance().setCategory(.ambient)
        for effect in SoundEffect.allCases {
            guard let url = effect.url, let player = try? AVAudioPlayer(contentsOf: url) else { continue }
            player.prepareToPlay()
            players[effect] = player
        }
    }

    @discardableResult
    func play(_ effect: SoundEffect) -> Bool {
        guard let player = players[effect] else { return false }
        player.currentTime = 0
        return player.play()
    }
}
