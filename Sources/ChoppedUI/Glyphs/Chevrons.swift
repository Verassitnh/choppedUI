import SwiftUI

struct SmallChevron: View {
    var body: some View {
        Path { p in
            p.move(to: CGPoint(x: 1, y: 1))
            p.addLine(to: CGPoint(x: 6, y: 6))
            p.addLine(to: CGPoint(x: 1, y: 11))
        }
        .stroke(ChartColor.dim, style: StrokeStyle(lineWidth: 1.6, lineCap: .round, lineJoin: .round))
        .frame(width: 7, height: 12)
    }
}

struct BackChevron: View {
    var body: some View {
        Path { p in
            p.move(to: CGPoint(x: 9, y: 2))
            p.addLine(to: CGPoint(x: 2, y: 9))
            p.addLine(to: CGPoint(x: 9, y: 16))
        }
        .stroke(Color.white, style: StrokeStyle(lineWidth: 2.4, lineCap: .round, lineJoin: .round))
        .frame(width: 11, height: 18)
    }
}
