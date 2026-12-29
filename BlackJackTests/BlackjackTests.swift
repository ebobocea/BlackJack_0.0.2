import Foundation
import Testing
@testable import BlackJack

private func cards(_ codes: String) -> [Card] {
    codes.split(separator: " ").map { Card(code: String($0))! }
}

private func hand(_ codes: String) -> Hand { Hand(cards: cards(codes)) }

/// Cards are dealt player, dealer, player, dealer (hole card), then as drawn.
private func dealt(_ codes: String, bet: Int = 100, bankroll: Int = 1_000) -> BlackjackGame {
    var game = BlackjackGame(bankroll: bankroll, shoe: Shoe(stacked: cards(codes)), reshuffles: false)
    game.add(chip: bet)
    game.startDeal()
    while game.phase == .dealing { game.advance() }
    return game
}

private func finish(_ game: inout BlackjackGame) {
    while game.isAutomatic { game.advance() }
}

@Suite struct HandTests {
    @Test(arguments: [
        ("AS KH", 21, true), ("AS AH", 12, true), ("AS AH 9C", 21, true), ("5S AH 9C", 15, false),
        ("10S 5H AH", 16, false), ("AS AH AD AC", 14, true), ("KS QH 5C", 25, false), ("9S 7H", 16, false),
    ])
    func totals(codes: String, total: Int, isSoft: Bool) {
        #expect(hand(codes).total == total)
        #expect(hand(codes).isSoft == isSoft)
    }

    /// The 2022 version shared one "soft" flag between hands, which hid later busts.
    @Test func softHandDoesNotAffectNextHand() {
        #expect(hand("AS 6H").isSoft)
        #expect(hand("KS QH 5C").isBust)
    }

    /// The 2022 version called any 21 with an ace a blackjack.
    @Test func onlyTwoCardsMakeBlackjack() {
        #expect(hand("AS KH").isBlackjack)
        #expect(!hand("AS 5H 5C").isBlackjack)
        #expect(!Hand(cards: cards("AS KH"), isFromSplit: true).isBlackjack)
    }
}

@Suite struct ShoeTests {
    @Test func holdsFourFullDecks() {
        var shoe = Shoe(decks: 4)
        #expect(shoe.count == 208)
        var counts: [String: Int] = [:]
        for _ in 0..<208 { counts[shoe.draw().imageName, default: 0] += 1 }
        #expect(counts.count == 52)
        #expect(counts.values.allSatisfy { $0 == 4 })
        #expect(shoe.needsShuffle)
    }
}

@Suite struct RoundTests {
    @Test func blackjackPaysThreeToTwo() {
        var game = dealt("AS 9H KS 7D")
        finish(&game)
        #expect(game.hands[0].outcome == .blackjack)
        #expect(game.bankroll == 1_150)
        #expect(game.dealer.cards.count == 2)
    }

    /// The 2022 version gave this to the player.
    @Test func twoBlackjacksPush() {
        var game = dealt("AS AH KS KD")
        finish(&game)
        #expect(game.hands[0].outcome == .push)
        #expect(game.bankroll == 1_000)
    }

    @Test func dealerBlackjackEndsRoundBeforePlayerActs() {
        var game = dealt("9S KH 9D AD")
        #expect(game.phase == .dealerTurn)
        finish(&game)
        #expect(game.hands[0].outcome == .lose)
        #expect(game.bankroll == 900)
    }

    /// The 2022 version could replace "Player Bust" with "Dealer bust".
    @Test func playerBustLosesWithoutDealerDrawing() {
        var game = dealt("KS 6H 6S 10D KD KC")
        game.hit()
        finish(&game)
        #expect(game.hands[0].outcome == .bust)
        #expect(game.dealer.cards.count == 2)
        #expect(game.bankroll == 900)
    }

    @Test func dealerDrawsToSeventeenAndBusts() {
        var game = dealt("10S 6H 8S 10D KC")
        game.stand()
        finish(&game)
        #expect(game.dealer.total == 26)
        #expect(game.hands[0].outcome == .win)
        #expect(game.bankroll == 1_100)
    }

    @Test func dealerStandsOnSoftSeventeen() {
        var game = dealt("10S AH 8S 6D KC")
        game.stand()
        finish(&game)
        #expect(game.dealer.cards.count == 2)
        #expect(game.hands[0].outcome == .win)
    }

    @Test func hittingToTwentyOneEndsTurn() {
        var game = dealt("5S 10H 6S 9D KC")
        game.hit()
        #expect(game.phase == .dealerTurn)
    }

    @Test func doubleTakesOneCardAndDoublesBet() {
        var game = dealt("5S 10H 6S 9D 9C")
        game.double()
        #expect(game.phase == .dealerTurn)
        finish(&game)
        #expect(game.hands[0].bet == 200)
        #expect(game.bankroll == 1_200)
    }

    @Test func cannotDoubleOrSplitWithoutChips() {
        let game = dealt("8S 10H 8D 9D", bet: 100, bankroll: 150)
        #expect(!game.canDouble)
        #expect(!game.canSplit)
    }

    @Test func splitPlaysBothHands() {
        var game = dealt("8S 10H 8D 7D 3C 10C 10D")
        #expect(game.canSplit)
        game.split()
        #expect(game.hands.count == 2)
        #expect(game.bankroll == 800)
        game.hit()               // 8 3 10 = 21, moves on by itself
        #expect(game.activeIndex == 1)
        game.stand()             // 8 10 = 18 against 17
        finish(&game)
        #expect(game.hands.map(\.outcome) == [.win, .win])
        #expect(game.bankroll == 1_200)
    }

    @Test func splitAcesGetOneCardAndNoBlackjackBonus() {
        var game = dealt("AS 10H AD 7D KC 5C")
        game.split()
        #expect(game.phase == .dealerTurn)
        finish(&game)
        #expect(game.hands.map(\.outcome) == [.win, .lose])
        #expect(game.bankroll == 1_000)
    }

    @Test func splitStopsAtFourHands() {
        var game = dealt("8S 10H 8D 7D 8C 8H 8S 8D 8C 8H")
        for _ in 0..<3 { game.split() }
        #expect(game.hands.count == 4)
        #expect(!game.canSplit)
    }
}

@Suite struct BettingTests {
    @Test func cannotBetMoreThanBankroll() {
        var game = BlackjackGame(bankroll: 60)
        game.add(chip: 50)
        game.add(chip: 50)
        #expect(game.bet == 50)
        #expect(game.balance == 10)
    }

    @Test func betDropsToWhatIsLeftAndBrokePlayerCanRefill() {
        var game = dealt("KS 10H 6S 10D KC", bet: 100, bankroll: 145)
        game.hit()
        finish(&game)
        game.newRound()
        #expect(game.bet == 40)

        var broke = BlackjackGame(bankroll: 5)
        #expect(broke.isBroke)
        broke.refillBankroll()
        #expect(broke.bankroll == BlackjackGame.startingBankroll)
    }

    /// Plays many random rounds and checks the chips always add up.
    @Test func randomPlayKeepsBankrollConsistent() {
        var game = BlackjackGame(bankroll: 1_000_000)
        for _ in 0..<5_000 {
            let before = game.bankroll
            game.newRound()
            if game.bet == 0 { game.add(chip: 100) }
            game.startDeal()
            finish(&game)
            while game.canAct {
                switch Int.random(in: 0..<4) {
                case 0 where game.canSplit: game.split()
                case 1 where game.canDouble: game.double()
                case 2: game.hit()
                default: game.stand()
                }
            }
            finish(&game)
            #expect(game.phase == .settled)
            #expect(game.bankroll == before + game.lastNet)
            #expect(game.hands.allSatisfy { $0.outcome != nil })
        }
    }
}
