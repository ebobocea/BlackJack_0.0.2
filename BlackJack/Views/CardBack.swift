import SwiftUI

/// An original card back: a gold lattice on burgundy with a spade in the middle.
struct CardBack: View {
    let height: CGFloat

    private static let burgundy = Color(red: 0.42, green: 0.06, blue: 0.13)

    var body: some View {
        let corner = height * 0.045
        let border = height * 0.035

        ZStack {
            RoundedRectangle(cornerRadius: corner).fill(.white)
            Lattice(columns: 6)
                .stroke(Color.gold.opacity(0.55), lineWidth: max(height * 0.004, 0.5))
                .background(Self.burgundy)
                .clipShape(.rect(cornerRadius: corner * 0.6))
                .padding(border)
            RoundedRectangle(cornerRadius: corner * 0.4)
                .strokeBorder(Color.gold, lineWidth: max(height * 0.007, 0.75))
                .padding(border * 1.9)
            Circle()
                .fill(Self.burgundy)
                .overlay(Circle().strokeBorder(Color.gold, lineWidth: max(height * 0.009, 0.75)))
                .overlay {
                    Image(systemName: "suit.spade.fill")
                        .resizable()
                        .scaledToFit()
                        .foregroundStyle(Color.gold)
                        .padding(height * 0.065)
                }
                .frame(width: height * 0.27, height: height * 0.27)
        }
        .frame(width: height * CardView.aspectRatio, height: height)
    }
}

/// Evenly spaced diamonds, symmetrical around the centre.
private struct Lattice: Shape {
    let columns: Int

    func path(in rect: CGRect) -> Path {
        let cell = rect.width / CGFloat(columns)
        let rows = Int((rect.height / cell / 1.4).rounded())
        let rowHeight = rect.height / CGFloat(rows)
        var path = Path()
        for row in 0..<rows {
            for column in 0..<columns {
                let box = CGRect(x: rect.minX + CGFloat(column) * cell,
                                 y: rect.minY + CGFloat(row) * rowHeight, width: cell, height: rowHeight)
                path.addLines([CGPoint(x: box.midX, y: box.minY), CGPoint(x: box.maxX, y: box.midY),
                               CGPoint(x: box.midX, y: box.maxY), CGPoint(x: box.minX, y: box.midY)])
                path.closeSubpath()
            }
        }
        return path
    }
}

#Preview {
    CardBack(height: 300).padding(60).background(Color.feltLight)
}
