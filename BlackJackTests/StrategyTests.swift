import Testing
@testable import BlackJack

/// Each row lists the best move against a dealer 2, 3, 4, 5, 6, 7, 8, 9, 10 and ace.
@Suite struct StrategyTests {
    @Test(arguments: [
        // Hard totals
        ("5S 3H", "HHHHHHHHHH"), ("5S 4H", "HDDDDHHHHH"), ("6S 4H", "DDDDDDDDHH"),
        ("6S 5H", "DDDDDDDDDH"), ("10S 2H", "HHSSSHHHHH"), ("10S 3H", "SSSSSHHHHH"),
        ("10S 6H", "SSSSSHHHHH"), ("10S 7H", "SSSSSSSSSS"),
        // Soft totals
        ("AS 2H", "HHHDDHHHHH"), ("AS 3H", "HHHDDHHHHH"), ("AS 4H", "HHDDDHHHHH"),
        ("AS 5H", "HHDDDHHHHH"), ("AS 6H", "HDDDDHHHHH"), ("AS 7H", "SDDDDSSHHH"),
        ("AS 8H", "SSSSSSSSSS"), ("AS 9H", "SSSSSSSSSS"),
        // Pairs, where P is split
        ("2S 2H", "PPPPPPHHHH"), ("3S 3H", "PPPPPPHHHH"), ("4S 4H", "HHHPPHHHHH"),
        ("5S 5H", "DDDDDDDDHH"), ("6S 6H", "PPPPPHHHHH"), ("7S 7H", "PPPPPPHHHH"),
        ("8S 8H", "PPPPPPPPPP"), ("9S 9H", "PPPPPSPPSS"), ("KS QH", "SSSSSSSSSS"),
        ("AS AH", "PPPPPPPPPP"),
    ])
    func matchesBasicStrategy(codes: String, expected: String) {
        let hand = Hand(cards: codes.split(separator: " ").map { Card(code: String($0))! })
        let dealerRanks: [Rank] = [.two, .three, .four, .five, .six, .seven, .eight, .nine, .ten, .ace]
        let letters: [Move: Character] = [.hit: "H", .stand: "S", .double: "D", .split: "P"]
        let moves = dealerRanks.map {
            letters[Strategy.hint(for: hand, dealerCard: Card($0, .clubs), canDouble: true, canSplit: true).move]!
        }
        #expect(String(moves) == expected)
    }

    /// Hints must never suggest a button that is switched off.
    @Test func fallsBackWhenDoubleOrSplitIsUnavailable() {
        func move(_ codes: String, against dealer: Rank) -> Move {
            let hand = Hand(cards: codes.split(separator: " ").map { Card(code: String($0))! })
            return Strategy.hint(for: hand, dealerCard: Card(dealer, .clubs), canDouble: false, canSplit: false).move
        }
        #expect(move("6S 5H", against: .six) == .hit)
        #expect(move("AS 7H", against: .six) == .stand)
        #expect(move("8S 8H", against: .ten) == .hit)
        #expect(move("AS AH", against: .six) == .hit)
    }

    @Test func noHintBeforeTheDeal() {
        #expect(BlackjackGame().hint == nil)
    }
}
