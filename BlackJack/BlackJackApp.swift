import SwiftUI

@main
struct BlackJackApp: App {
    @State private var model = GameModel()

    var body: some Scene {
        WindowGroup {
            TableView(model: model)
                .preferredColorScheme(.dark)
        }
    }
}
