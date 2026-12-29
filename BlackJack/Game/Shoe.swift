import Foundation

struct Shoe {
    private let decks: Int
    private var cards: [Card]

    init(decks: Int = 4) {
        self.decks = decks
        cards = Self.shuffledCards(decks: decks)
    }

    /// A shoe that deals the given cards in order. Used by tests.
    init(stacked cards: [Card]) {
        decks = 4
        self.cards = cards.reversed()
    }

    var count: Int { cards.count }

    /// Casinos reshuffle between rounds once about a quarter of the shoe is left.
    var needsShuffle: Bool { cards.count < decks * 52 / 4 }

    mutating func shuffle() { cards = Self.shuffledCards(decks: decks) }

    mutating func draw() -> Card {
        if cards.isEmpty { shuffle() }
        return cards.removeLast()
    }

    private static func shuffledCards(decks: Int) -> [Card] {
        (0..<decks).flatMap { _ in
            Suit.allCases.flatMap { suit in Rank.allCases.map { Card($0, suit) } }
        }.shuffled()
    }
}
