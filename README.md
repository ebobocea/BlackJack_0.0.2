# BlackJack

A blackjack game for iPhone and iPad, written in SwiftUI. It uses play chips only.

<p>
  <img src="docs/hint.png" width="260" alt="A pair of eights against a dealer six, with a hint to split">
  <img src="docs/win.png" width="260" alt="Two split hands winning after the dealer busts">
</p>

## Features

- Bet with chips, hit, stand, double, and split up to four hands
- Tap the light bulb for the best move and the reason behind it
- Balance and statistics are saved between games
- Card, chip and win sounds, with a mute button
- Dealing and card-flip animations, haptics and VoiceOver labels
- Layouts for iPhone and iPad

## House rules

- Four decks, reshuffled between rounds when about a quarter of the cards are left
- Blackjack pays 3 to 2
- Dealer stands on all 17s and checks for blackjack before you play
- Double on any first two cards, including after a split
- Split aces get one card each

## Running it

You need Xcode 16 or later and iOS 17 or later.

1. Open `BlackJack.xcodeproj`.
2. Choose an iPhone or iPad simulator and press Run.
3. Press Command-U to run the tests.

To run it on your own device, choose your team under Signing & Capabilities.

Debug builds can deal chosen cards, which helps when testing a rule. Add a launch
argument such as `-cards 8S,6H,8D,10D`. Cards go to the player, the dealer, the
player, then the dealer's hole card.

## How it's organised

| Path | What it does |
| --- | --- |
| `BlackJack/Game/BlackjackGame.swift` | The rules, with no knowledge of the screen |
| `BlackJack/Game/Strategy.swift` | Basic strategy behind the hints |
| `BlackJack/Game/GameModel.swift` | Pacing, animation, sound and saving |
| `BlackJack/Sounds/` | Sound effects, made by `Tools/make_sounds.py` |
| `BlackJack/Views/` | The table, cards and controls |
| `BlackJackTests/` | Tests for the rules and the strategy |

## History

I wrote the first version in 2022 with UIKit. In December 2026 I rebuilt it in SwiftUI
with help from Claude, fixed the rule bugs and added tests. The original is still in
the commit history.
