import SwiftUI

struct StatsView: View {
    let model: GameModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let stats = model.stats
        NavigationStack {
            List {
                Section {
                    LabeledContent("Hands played", value: stats.played, format: .number)
                    LabeledContent("Won", value: stats.won, format: .number)
                    LabeledContent("Lost", value: stats.lost, format: .number)
                    LabeledContent("Pushed", value: stats.pushed, format: .number)
                    LabeledContent("Blackjacks", value: stats.blackjacks, format: .number)
                    LabeledContent("Highest balance", value: stats.highestBankroll, format: .number)
                }
                Section("House rules") {
                    Text("Blackjack pays 3 to 2")
                    Text("Dealer stands on all 17s")
                    Text("Double on any first two cards")
                    Text("Split pairs up to four hands. Split aces get one card each.")
                }
                Section {
                    Button("Reset statistics", role: .destructive) { model.resetStats() }
                        .disabled(stats.played == 0)
                }
            }
            .navigationTitle("Statistics")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
