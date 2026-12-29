import Foundation
import Testing
@testable import BlackJack

@Suite struct SoundTests {
    @Test(arguments: SoundEffect.allCases)
    func soundFileIsInTheApp(effect: SoundEffect) {
        #expect(effect.url != nil)
    }

    /// Plays one round and collects the sound for every step.
    private func sounds(_ codes: String, play: (inout BlackjackGame) -> Void) -> [SoundEffect?] {
        let cards = codes.split(separator: " ").map { Card(code: String($0))! }
        var game = BlackjackGame(shoe: Shoe(stacked: cards), reshuffles: false)
        var result: [SoundEffect?] = []
        func step(_ change: (inout BlackjackGame) -> Void) {
            let old = game
            change(&game)
            result.append(SoundEffect.between(old, game))
        }
        step { $0.add(chip: 100) }
        step { $0.startDeal() }
        while game.isAutomatic { step { $0.advance() } }
        step(play)
        while game.isAutomatic { step { $0.advance() } }
        return result
    }

    @Test func winningRound() {
        // Bet, start, four cards, stand, hole card, win.
        #expect(sounds("10S 10H 9S 7D") { $0.stand() }
            == [.chip, nil, .card, .card, .card, .card, nil, .card, .win])
    }

    @Test func losingRoundEndsQuietly() {
        #expect(sounds("10S 10H 7S 9D") { $0.stand() }.last == .some(nil))
    }

    @Test func muteIsRemembered() async {
        await MainActor.run {
            let name = "SoundTests"
            let defaults = UserDefaults(suiteName: name)!
            defaults.removePersistentDomain(forName: name)
            let model = GameModel(defaults: defaults)
            #expect(!model.isMuted)
            model.isMuted = true
            #expect(GameModel(defaults: defaults).isMuted)
            defaults.removePersistentDomain(forName: name)
        }
    }
}
