import Foundation

/// The rules of the game, with no knowledge of the screen.
///
/// The dealer stands on every 17, blackjack pays 3 to 2, any first two cards can
/// be doubled, pairs can be split up to four hands, and split aces get one card each.
struct BlackjackGame {
    enum Phase { case betting, dealing, playerTurn, dealerTurn, settled }

    static let startingBankroll = 1_000
    static let minimumBet = 10
    static let maximumHands = 4

    private(set) var phase = Phase.betting
    private(set) var bankroll: Int
    private(set) var bet = 0
    private(set) var dealer = Hand()
    private(set) var isHoleCardHidden = true
    private(set) var hands: [Hand] = []
    private(set) var activeIndex = 0
    private(set) var lastNet = 0
    private var shoe: Shoe
    private let reshuffles: Bool

    init(bankroll: Int = startingBankroll, shoe: Shoe = Shoe(), reshuffles: Bool = true) {
        self.bankroll = bankroll
        self.shoe = shoe
        self.reshuffles = reshuffles
    }

    // MARK: Betting

    /// Chips not tied up in the current bet.
    var balance: Int { phase == .betting ? bankroll - bet : bankroll }
    var isBroke: Bool { (phase == .betting || phase == .settled) && bankroll < Self.minimumBet }
    var canDeal: Bool { phase == .betting && bet >= Self.minimumBet }

    func canAdd(chip: Int) -> Bool { phase == .betting && chip > 0 && chip <= balance }

    mutating func add(chip: Int) {
        if canAdd(chip: chip) { bet += chip }
    }

    mutating func clearBet() {
        if phase == .betting { bet = 0 }
    }

    mutating func refillBankroll() {
        guard isBroke else { return }
        bankroll = Self.startingBankroll
        newRound()
    }

    var cardsOnTable: Int { hands.reduce(dealer.cards.count) { $0 + $1.cards.count } }

    // MARK: Round flow

    /// Clears the table and keeps the same bet, lowered if it is no longer affordable.
    mutating func newRound() {
        guard phase == .settled || phase == .betting else { return }
        phase = .betting
        hands = []
        dealer = Hand()
        isHoleCardHidden = true
        activeIndex = 0
        let step = Self.minimumBet
        bet = min(bet, bankroll / step * step)
    }

    mutating func startDeal() {
        guard canDeal else { return }
        if reshuffles && shoe.needsShuffle { shoe.shuffle() }
        bankroll -= bet
        hands = [Hand(bet: bet)]
        dealer = Hand()
        isHoleCardHidden = true
        activeIndex = 0
        phase = .dealing
    }

    /// True when the table moves by itself and `advance()` should be called.
    var isAutomatic: Bool { phase == .dealing || phase == .dealerTurn }

    /// Performs one visible step of the deal or of the dealer's turn.
    mutating func advance() {
        switch phase {
        case .dealing:
            if hands[0].cards.count == dealer.cards.count {
                hands[0].cards.append(shoe.draw())
            } else {
                dealer.cards.append(shoe.draw())
            }
            if dealer.cards.count == 2 {
                // The dealer checks for blackjack before the player acts.
                phase = hands[0].isBlackjack || dealer.isBlackjack ? .dealerTurn : .playerTurn
            }
        case .dealerTurn:
            if isHoleCardHidden {
                isHoleCardHidden = false
            } else if dealer.total < 17 && hands.contains(where: { !$0.isBust && !$0.isBlackjack }) {
                dealer.cards.append(shoe.draw())
            } else {
                settle()
            }
        case .betting, .playerTurn, .settled:
            break
        }
    }

    // MARK: Player actions

    var canAct: Bool { phase == .playerTurn }

    var canDouble: Bool {
        canAct && hands[activeIndex].cards.count == 2 && bankroll >= hands[activeIndex].bet
    }

    var canSplit: Bool {
        canAct && hands[activeIndex].isPair && hands.count < Self.maximumHands
            && bankroll >= hands[activeIndex].bet
    }

    mutating func hit() {
        guard canAct else { return }
        hands[activeIndex].cards.append(shoe.draw())
        moveToNextHandIfNeeded()
    }

    mutating func stand() {
        guard canAct else { return }
        hands[activeIndex].isStanding = true
        moveToNextHandIfNeeded()
    }

    mutating func double() {
        guard canDouble else { return }
        bankroll -= hands[activeIndex].bet
        hands[activeIndex].bet *= 2
        hands[activeIndex].isDoubled = true
        hands[activeIndex].isStanding = true
        hands[activeIndex].cards.append(shoe.draw())
        moveToNextHandIfNeeded()
    }

    mutating func split() {
        guard canSplit else { return }
        let areAces = hands[activeIndex].cards[0].rank == .ace
        bankroll -= hands[activeIndex].bet

        var second = Hand(bet: hands[activeIndex].bet, isFromSplit: true)
        second.cards = [hands[activeIndex].cards.removeLast()]
        hands[activeIndex].isFromSplit = true
        hands.insert(second, at: activeIndex + 1)

        for index in [activeIndex, activeIndex + 1] {
            hands[index].cards.append(shoe.draw())
            hands[index].isStanding = areAces
        }
        moveToNextHandIfNeeded()
    }

    private mutating func moveToNextHandIfNeeded() {
        while hands[activeIndex].isFinished {
            guard activeIndex + 1 < hands.count else {
                phase = .dealerTurn
                return
            }
            activeIndex += 1
        }
    }

    private mutating func settle() {
        var returned = 0
        for index in hands.indices {
            let outcome = Outcome.of(hands[index], against: dealer)
            hands[index].outcome = outcome
            returned += outcome.payout(for: hands[index].bet)
        }
        bankroll += returned
        lastNet = returned - hands.reduce(0) { $0 + $1.bet }
        phase = .settled
    }
}
