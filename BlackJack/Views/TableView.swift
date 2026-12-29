import SwiftUI

struct TableView: View {
    let model: GameModel
    @State private var isShowingStats = false

    private var game: BlackjackGame { model.game }

    var body: some View {
        GeometryReader { proxy in
            // Everything except the two rows of cards needs about 400 points.
            let cardHeight = max(min(proxy.size.height * 0.21, (proxy.size.height - 400) / 2, 240), 70)
            let width = proxy.size.width - 32

            VStack(spacing: 0) {
                header
                Spacer(minLength: 8)
                dealerArea(cardHeight: cardHeight, width: width)
                Spacer(minLength: 8)
                message
                Spacer(minLength: 8)
                playerArea(cardHeight: cardHeight, width: width)
                Spacer(minLength: 8)
                controls
                    .frame(maxWidth: 520)
                    .frame(height: 136, alignment: .bottom)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 8)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background {
            RadialGradient(colors: [.feltLight, .feltDark], center: .center, startRadius: 20, endRadius: 620)
                .ignoresSafeArea()
        }
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .sheet(isPresented: $isShowingStats) { StatsView(model: model) }
        .sensoryFeedback(.impact(weight: .light), trigger: game.cardsOnTable)
        .sensoryFeedback(.selection, trigger: game.bet)
        .sensoryFeedback(trigger: game.phase) { _, phase in
            guard phase == .settled else { return nil }
            return game.lastNet > 0 ? .success : game.lastNet < 0 ? .error : .warning
        }
    }

    // MARK: Header

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 0) {
                Text("Balance").font(.caption).foregroundStyle(.white.opacity(0.7))
                Text(game.balance, format: .number)
                    .font(.title2.bold().monospacedDigit())
                    .foregroundStyle(Color.gold)
                    .contentTransition(.numericText())
            }
            .accessibilityElement(children: .combine)
            Spacer()
            HeaderButton(systemImage: "lightbulb.fill", label: "Hint") { model.showHint() }
                .disabled(!game.canAct)
            HeaderButton(systemImage: model.isMuted ? "speaker.slash.fill" : "speaker.wave.2.fill",
                         label: model.isMuted ? "Turn sounds on" : "Mute sounds") { model.isMuted.toggle() }
            HeaderButton(systemImage: "chart.bar.fill", label: "Statistics and rules") { isShowingStats = true }
        }
        .padding(.top, 4)
    }

    // MARK: Hands

    private func dealerArea(cardHeight: CGFloat, width: CGFloat) -> some View {
        VStack(spacing: 10) {
            HStack {
                Text("Dealer").font(.subheadline.weight(.semibold)).foregroundStyle(.white.opacity(0.8))
                if !game.dealer.cards.isEmpty { TotalBadge(hand: visibleDealerHand) }
            }
            .frame(height: 30)
            ZStack {
                if game.dealer.cards.isEmpty { emptySlot(cardHeight: cardHeight) }
                CardFan(cards: game.dealer.cards, hidesSecondCard: game.isHoleCardHidden,
                        cardHeight: cardHeight, maxWidth: width)
            }
        }
    }

    /// The dealer's hand as the player can see it.
    private var visibleDealerHand: Hand {
        var hand = game.dealer
        if game.isHoleCardHidden { hand.cards = Array(hand.cards.prefix(1)) }
        return hand
    }

    private func playerArea(cardHeight: CGFloat, width: CGFloat) -> some View {
        let count = CGFloat(max(game.hands.count, 1))
        let handWidth = (width - 10 * (count - 1)) / count
        // Leave room for at least one overlapping card when hands are side by side.
        let height = min(cardHeight, handWidth / (CardView.aspectRatio * 1.5))

        return VStack(spacing: 10) {
            if game.hands.isEmpty {
                emptySlot(cardHeight: cardHeight)
                Text("You").font(.subheadline.weight(.semibold)).foregroundStyle(.white.opacity(0.8))
                    .frame(height: 52)
            } else {
                HStack(alignment: .bottom, spacing: 10) {
                    ForEach(Array(game.hands.enumerated()), id: \.element.id) { index, hand in
                        let isActive = game.canAct && index == game.activeIndex
                        VStack(spacing: 10) {
                            CardFan(cards: hand.cards, cardHeight: height, maxWidth: handWidth)
                            VStack(spacing: 4) {
                                if !hand.cards.isEmpty { TotalBadge(hand: hand, isActive: isActive) }
                                Text(handCaption(hand))
                                    .font(.caption.weight(.semibold).monospacedDigit())
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.7)
                                    .foregroundStyle(.white.opacity(0.85))
                            }
                            .frame(height: 52, alignment: .top)
                        }
                        .frame(width: handWidth)
                        .brightness(game.canAct && !isActive ? -0.3 : 0)
                    }
                }
                .frame(height: cardHeight + 62, alignment: .bottom)
            }
        }
    }

    private func handCaption(_ hand: Hand) -> String {
        if game.hands.count > 1, let outcome = hand.outcome {
            return outcome == .lose ? "Lost" : outcome == .win ? "Won" : outcome.title
        }
        return "Bet \(hand.bet.formatted())"
    }

    private func emptySlot(cardHeight: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: 8)
            .strokeBorder(.white.opacity(0.25), style: StrokeStyle(lineWidth: 2, dash: [7, 6]))
            .frame(width: cardHeight * CardView.aspectRatio, height: cardHeight)
            .accessibilityHidden(true)
    }

    // MARK: Message

    private var message: some View {
        VStack(spacing: 2) {
            if game.phase == .settled {
                Text(resultTitle).font(.title.bold()).foregroundStyle(.white)
                Text(netText).font(.headline.monospacedDigit()).foregroundStyle(Color.gold)
            } else if let hint = model.hint {
                Label(hint.move.rawValue, systemImage: "lightbulb.fill")
                    .font(.title2.bold()).foregroundStyle(Color.gold)
                Text(hint.reason).font(.subheadline).foregroundStyle(.white)
            } else {
                Text("Blackjack pays 3 to 2").font(.headline).foregroundStyle(Color.gold.opacity(0.85))
                Text("Dealer stands on all 17s").font(.caption).foregroundStyle(.white.opacity(0.65))
            }
        }
        .frame(height: 66)
        .accessibilityElement(children: .combine)
    }

    private var resultTitle: String {
        if game.hands.count == 1, let outcome = game.hands[0].outcome {
            if outcome == .lose && game.dealer.isBlackjack { return "Dealer has blackjack" }
            if outcome == .win && game.dealer.isBust { return "Dealer busts" }
            return outcome.title
        }
        return game.lastNet > 0 ? "You win" : game.lastNet < 0 ? "Dealer wins" : "Even"
    }

    private var netText: String {
        game.lastNet == 0 ? "Bet returned" : game.lastNet.formatted(.number.sign(strategy: .always()))
    }

    // MARK: Controls

    @ViewBuilder private var controls: some View {
        if game.isBroke {
            VStack(spacing: 12) {
                Text("You're out of chips").font(.headline).foregroundStyle(.white)
                TableButton("Get \(BlackjackGame.startingBankroll.formatted()) more", isPrimary: true) { model.refill() }
            }
        } else {
            switch game.phase {
            case .betting:
                VStack(spacing: 14) {
                    HStack(spacing: 14) {
                        ForEach([10, 50, 100, 500], id: \.self) { value in
                            ChipButton(value: value) { model.add(chip: value) }
                                .disabled(!game.canAdd(chip: value))
                        }
                    }
                    HStack(spacing: 12) {
                        TableButton("Clear") { model.clearBet() }.disabled(game.bet == 0)
                        TableButton(game.bet == 0 ? "Place a bet" : "Deal for \(game.bet.formatted())",
                                    isPrimary: true) { model.deal() }
                            .disabled(!game.canDeal)
                    }
                }
            case .dealing, .playerTurn, .dealerTurn:
                VStack(spacing: 12) {
                    HStack(spacing: 12) {
                        TableButton("Double") { model.double() }.disabled(!game.canDouble)
                        TableButton("Split") { model.split() }.disabled(!game.canSplit)
                    }
                    HStack(spacing: 12) {
                        TableButton("Stand") { model.stand() }.disabled(!game.canAct)
                        TableButton("Hit", isPrimary: true) { model.hit() }.disabled(!game.canAct)
                    }
                }
            case .settled:
                HStack(spacing: 12) {
                    TableButton("Change bet") { model.newRound() }
                    TableButton("Deal again", isPrimary: true) { model.deal() }
                }
            }
        }
    }
}

#Preview {
    TableView(model: GameModel())
}
