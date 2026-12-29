import SwiftUI

struct CardView: View {
    static let aspectRatio: CGFloat = 691 / 1056

    let card: Card
    var isFaceUp = true
    let height: CGFloat

    var body: some View {
        ZStack {
            face("red_back").opacity(isFaceUp ? 0 : 1)
            face(card.imageName)
                .rotation3DEffect(.degrees(180), axis: (0, 1, 0))
                .opacity(isFaceUp ? 1 : 0)
        }
        .rotation3DEffect(.degrees(isFaceUp ? 180 : 0), axis: (0, 1, 0), perspective: 0.4)
        .shadow(color: .black.opacity(0.3), radius: 3, y: 2)
        .accessibilityElement()
        .accessibilityLabel(isFaceUp ? card.name : "Face-down card")
    }

    private func face(_ name: String) -> some View {
        Image(name)
            .resizable()
            .frame(width: height * Self.aspectRatio, height: height)
            .clipShape(.rect(cornerRadius: height * 0.045))
    }
}

/// A row of overlapping cards that tightens up to stay within `maxWidth`.
struct CardFan: View {
    let cards: [Card]
    var hidesSecondCard = false
    let cardHeight: CGFloat
    let maxWidth: CGFloat

    var body: some View {
        let cardWidth = cardHeight * CardView.aspectRatio
        let gaps = CGFloat(max(cards.count - 1, 1))
        let step = max(min(cardWidth * 0.5, (maxWidth - cardWidth) / gaps), 8)

        HStack(spacing: step - cardWidth) {
            ForEach(Array(cards.enumerated()), id: \.element.id) { index, card in
                CardView(card: card, isFaceUp: !(hidesSecondCard && index == 1), height: cardHeight)
                    .transition(.asymmetric(insertion: .offset(x: 250, y: -250).combined(with: .opacity),
                                            removal: .opacity))
            }
        }
        .frame(height: cardHeight)
    }
}
