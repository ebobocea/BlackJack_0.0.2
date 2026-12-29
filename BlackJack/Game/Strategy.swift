import Foundation

enum Move: String {
    case hit = "Hit", stand = "Stand", double = "Double", split = "Split"
}

struct Hint: Equatable {
    let move: Move
    let reason: String
}

/// Basic strategy for this table's rules: four decks, dealer stands on all 17s,
/// doubling after a split allowed.
enum Strategy {
    static func hint(for hand: Hand, dealerCard: Card, canDouble: Bool, canSplit: Bool) -> Hint {
        // 2 to 10, with an ace as 11.
        let dealer = dealerCard.rank == .ace ? 11 : dealerCard.rank.value

        if canSplit, hand.isPair, let reason = splitReason(hand.cards[0].rank, dealer) {
            return Hint(move: .split, reason: reason)
        }
        return hand.isSoft
            ? softHint(hand.total, dealer, canDouble: canDouble)
            : hardHint(hand.total, dealer, canDouble: canDouble)
    }

    private static func splitReason(_ rank: Rank, _ dealer: Int) -> String? {
        switch rank.value {
        case 1: "Two chances to reach 21"
        case 8: "16 is the worst total to play"
        case 9 where dealer <= 9 && dealer != 7: "Two 9s beat a total of 18 here"
        case 2 where dealer <= 7, 3 where dealer <= 7, 7 where dealer <= 7, 6 where dealer <= 6:
            "Two new hands beat this total"
        case 4 where dealer == 5 || dealer == 6: "The dealer often busts from here"
        default: nil
        }
    }

    private static func softHint(_ total: Int, _ dealer: Int, canDouble: Bool) -> Hint {
        let doubleRange: ClosedRange<Int>? = switch total {
        case 13, 14: 5...6
        case 15, 16: 4...6
        case 17, 18: 3...6
        default: nil
        }
        if canDouble, let doubleRange, doubleRange.contains(dealer) {
            return Hint(move: .double, reason: "Dealer is weak and you can't bust")
        }
        if total >= 19 { return Hint(move: .stand, reason: "\(total) is already strong") }
        if total == 18 {
            return dealer <= 8
                ? Hint(move: .stand, reason: "18 holds up against this card")
                : Hint(move: .hit, reason: "18 is often not enough here")
        }
        return Hint(move: .hit, reason: "The ace means you can't bust")
    }

    private static func hardHint(_ total: Int, _ dealer: Int, canDouble: Bool) -> Hint {
        let doubleRange: ClosedRange<Int>? = switch total {
        case 9: 3...6
        case 10: 2...9
        case 11: 2...10
        default: nil
        }
        if canDouble, let doubleRange, doubleRange.contains(dealer) {
            return Hint(move: .double, reason: "Good odds with one more card")
        }
        if total >= 17 { return Hint(move: .stand, reason: "Too likely to bust from \(total)") }
        if total <= 11 { return Hint(move: .hit, reason: "No card can bust you") }
        let standRange = total == 12 ? 4...6 : 2...6
        return standRange.contains(dealer)
            ? Hint(move: .stand, reason: "Let the dealer risk busting")
            : Hint(move: .hit, reason: "\(total) loses too often here")
    }
}

extension BlackjackGame {
    /// The best move for the hand being played, or nil when it isn't the player's turn.
    var hint: Hint? {
        guard canAct, let dealerCard = dealer.cards.first else { return nil }
        return Strategy.hint(for: hands[activeIndex], dealerCard: dealerCard,
                             canDouble: canDouble, canSplit: canSplit)
    }
}
