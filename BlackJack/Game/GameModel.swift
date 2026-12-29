import SwiftUI

struct Stats: Codable, Equatable {
    var won = 0
    var lost = 0
    var pushed = 0
    var blackjacks = 0
    var highestBankroll = BlackjackGame.startingBankroll

    var played: Int { won + lost + pushed }

    mutating func record(_ hands: [Hand], bankroll: Int) {
        for outcome in hands.compactMap(\.outcome) {
            switch outcome {
            case .blackjack: won += 1; blackjacks += 1
            case .win: won += 1
            case .push: pushed += 1
            case .lose, .bust: lost += 1
            }
        }
        highestBankroll = max(highestBankroll, bankroll)
    }
}

/// Connects the rules to the screen: pacing, animation, sound and saving.
@MainActor @Observable
final class GameModel {
    private(set) var game: BlackjackGame
    private(set) var stats: Stats
    /// The hint on screen. Any move clears it.
    private(set) var hint: Hint?
    var isMuted: Bool {
        didSet { defaults.set(isMuted, forKey: Self.mutedKey) }
    }

    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let sounds = SoundPlayer()
    private static let bankrollKey = "bankroll"
    private static let statsKey = "stats"
    private static let mutedKey = "isMuted"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        isMuted = defaults.bool(forKey: Self.mutedKey)
        let bankroll = defaults.object(forKey: Self.bankrollKey) as? Int ?? BlackjackGame.startingBankroll
        stats = defaults.data(forKey: Self.statsKey)
            .flatMap { try? JSONDecoder().decode(Stats.self, from: $0) } ?? Stats()
        game = BlackjackGame(bankroll: bankroll)
        #if DEBUG
        // Launch with `-cards 8S,6H,8D,10C` to choose the first cards dealt.
        if let codes = defaults.string(forKey: "cards") {
            let cards = codes.split(separator: ",").compactMap { Card(code: String($0)) }
            game = BlackjackGame(bankroll: bankroll, shoe: Shoe(stacked: cards), reshuffles: false)
        }
        #endif
    }

    func add(chip: Int) { update { $0.add(chip: chip) } }
    func clearBet() { update { $0.clearBet() } }
    func hit() { update { $0.hit() } }
    func stand() { update { $0.stand() } }
    func double() { update { $0.double() } }
    func split() { update { $0.split() } }
    func showHint() { withAnimation { hint = game.hint } }
    func newRound() { update { $0.newRound() } }

    func deal() {
        update {
            $0.newRound()
            $0.startDeal()
        }
    }

    func refill() {
        update { $0.refillBankroll() }
        save()
    }

    func resetStats() {
        stats = Stats(highestBankroll: game.bankroll)
        save()
    }

    private func update(_ change: (inout BlackjackGame) -> Void) {
        let old = game
        withAnimation(.spring(duration: 0.4)) {
            hint = nil
            change(&game)
        }
        playSound(after: old)
        if game.isAutomatic && !old.isAutomatic {
            Task { await runAutomaticSteps() }
        }
    }

    private func runAutomaticSteps() async {
        while game.isAutomatic {
            try? await Task.sleep(for: .milliseconds(game.phase == .dealing ? 280 : 600))
            let old = game
            withAnimation(.spring(duration: 0.4)) { game.advance() }
            playSound(after: old)
        }
        if game.phase == .settled {
            stats.record(game.hands, bankroll: game.bankroll)
            save()
        }
    }

    private func playSound(after old: BlackjackGame) {
        if !isMuted, let effect = SoundEffect.between(old, game) { sounds.play(effect) }
    }

    /// Runs only between rounds, so quitting mid-hand gives the bet back.
    private func save() {
        defaults.set(game.bankroll, forKey: Self.bankrollKey)
        defaults.set(try? JSONEncoder().encode(stats), forKey: Self.statsKey)
    }
}
