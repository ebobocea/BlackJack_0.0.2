import Foundation

enum Suit: String, CaseIterable {
    case clubs = "C", diamonds = "D", hearts = "H", spades = "S"

    var name: String {
        switch self {
        case .clubs: "Clubs"
        case .diamonds: "Diamonds"
        case .hearts: "Hearts"
        case .spades: "Spades"
        }
    }
}

enum Rank: String, CaseIterable {
    case two = "2", three = "3", four = "4", five = "5", six = "6", seven = "7", eight = "8"
    case nine = "9", ten = "10", jack = "J", queen = "Q", king = "K", ace = "A"

    /// Aces count as 1 here. `Hand` upgrades one of them to 11 when it fits.
    var value: Int {
        switch self {
        case .ace: 1
        case .jack, .queen, .king: 10
        default: Int(rawValue)!
        }
    }

    var name: String {
        switch self {
        case .ace: "Ace"
        case .jack: "Jack"
        case .queen: "Queen"
        case .king: "King"
        default: rawValue
        }
    }
}

struct Card: Identifiable, Equatable {
    let id = UUID()
    let rank: Rank
    let suit: Suit

    init(_ rank: Rank, _ suit: Suit) {
        self.rank = rank
        self.suit = suit
    }

    /// Reads the short form used by the image names, such as "10H" or "AS".
    init?(code: String) {
        guard let last = code.last, let suit = Suit(rawValue: String(last)),
              let rank = Rank(rawValue: String(code.dropLast())) else { return nil }
        self.init(rank, suit)
    }

    var imageName: String { rank.rawValue + suit.rawValue }
    var name: String { "\(rank.name) of \(suit.name)" }
}
