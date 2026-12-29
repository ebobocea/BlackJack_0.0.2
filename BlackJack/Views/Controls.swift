import SwiftUI

extension Color {
    static let feltLight = Color(red: 0.07, green: 0.45, blue: 0.29)
    static let feltDark = Color(red: 0.02, green: 0.20, blue: 0.14)
    static let gold = Color(red: 0.96, green: 0.79, blue: 0.40)
}

struct ChipButton: View {
    let value: Int
    let action: () -> Void
    @Environment(\.isEnabled) private var isEnabled

    private var color: Color {
        switch value {
        case 10: Color(red: 0.13, green: 0.36, blue: 0.72)
        case 50: Color(red: 0.74, green: 0.15, blue: 0.17)
        case 100: Color(white: 0.13)
        default: Color(red: 0.42, green: 0.20, blue: 0.60)
        }
    }

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle().fill(color)
                Circle()
                    .strokeBorder(.white, style: StrokeStyle(lineWidth: 7, dash: [11, 13.1]))
                Circle().strokeBorder(.white.opacity(0.5), lineWidth: 1).padding(11)
                Text(value, format: .number)
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
            }
            .frame(width: 66, height: 66)
            .shadow(color: .black.opacity(0.35), radius: 3, y: 2)
            .opacity(isEnabled ? 1 : 0.35)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("Add \(value) to bet")
    }
}

struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.94 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

struct TableButton: View {
    let title: String
    var isPrimary = false
    let action: () -> Void
    @Environment(\.isEnabled) private var isEnabled

    init(_ title: String, isPrimary: Bool = false, action: @escaping () -> Void) {
        self.title = title
        self.isPrimary = isPrimary
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.headline)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(maxWidth: .infinity, minHeight: 54)
                .foregroundStyle(isPrimary ? Color.feltDark : .white)
                .background(isPrimary ? Color.gold : .black.opacity(0.35), in: .rect(cornerRadius: 14))
                .opacity(isEnabled ? 1 : 0.35)
        }
        .buttonStyle(PressStyle())
    }
}

struct HeaderButton: View {
    let systemImage: String
    let label: String
    let action: () -> Void
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .foregroundStyle(.white)
                .frame(width: 44, height: 44)
                .background(.black.opacity(0.3), in: .circle)
                .opacity(isEnabled ? 1 : 0.35)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
    }
}

struct TotalBadge: View {
    let hand: Hand
    var isActive = false

    var body: some View {
        Text(hand.isSoft && hand.total < 21 ? "Soft \(hand.total)" : "\(hand.total)")
            .font(.subheadline.bold().monospacedDigit())
            .lineLimit(1)
            .fixedSize()
            .foregroundStyle(isActive ? Color.feltDark : .white)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(isActive ? Color.gold : .black.opacity(0.4), in: .capsule)
            .accessibilityLabel("Total \(hand.isSoft ? "soft " : "")\(hand.total)")
    }
}
