import Foundation

struct Hand: Identifiable {
    let id = UUID()
    var cards: [Card] = []
    var bet = 0
    var isFromSplit = false
    var isDoubled = false
    var isStanding = false
    var outcome: Outcome?

    private var hardTotal: Int { cards.reduce(0) { $0 + $1.rank.value } }

    /// True while an ace is being counted as 11.
    var isSoft: Bool { cards.contains { $0.rank == .ace } && hardTotal <= 11 }
    var total: Int { isSoft ? hardTotal + 10 : hardTotal }
    var isBust: Bool { total > 21 }

    /// Only the first two cards make a blackjack, and not after a split.
    var isBlackjack: Bool { cards.count == 2 && total == 21 && !isFromSplit }
    var isPair: Bool { cards.count == 2 && cards[0].rank.value == cards[1].rank.value }
    var isFinished: Bool { isStanding || total >= 21 }
}

enum Outcome: Equatable {
    case blackjack, win, push, lose, bust

    static func of(_ player: Hand, against dealer: Hand) -> Outcome {
        if player.isBust { return .bust }
        if player.isBlackjack { return dealer.isBlackjack ? .push : .blackjack }
        if dealer.isBlackjack { return .lose }
        if dealer.isBust || player.total > dealer.total { return .win }
        return player.total == dealer.total ? .push : .lose
    }

    /// Chips handed back to the player, including the original bet.
    func payout(for bet: Int) -> Int {
        switch self {
        case .blackjack: bet + bet * 3 / 2
        case .win: bet * 2
        case .push: bet
        case .lose, .bust: 0
        }
    }

    var title: String {
        switch self {
        case .blackjack: "Blackjack!"
        case .win: "You win"
        case .push: "Push"
        case .lose: "Dealer wins"
        case .bust: "Bust"
        }
    }
}
