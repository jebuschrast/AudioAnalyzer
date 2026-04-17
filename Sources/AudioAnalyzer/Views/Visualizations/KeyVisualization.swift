import SwiftUI

struct KeyVisualization: View {
    let chromagramData: [Double]
    let currentKey: String

    private let notes = ["C", "C♯", "D", "D♯", "E", "F", "F♯", "G", "G♯", "A", "A♯", "B"]

    var body: some View {
        ZStack {
            // Chromagram wheel
            ForEach(0..<12, id: \.self) { index in
                ChromagramBar(
                    value: chromagramData[index],
                    angle: Double(index) * 30.0,
                    note: notes[index],
                    isActive: currentKey.contains(notes[index])
                )
            }

            // Center circle
            Circle()
                .fill(
                    RadialGradient(
                        colors: [.purple.opacity(0.8), .purple.opacity(0.3)],
                        center: .center,
                        startRadius: 0,
                        endRadius: 50
                    )
                )
                .frame(width: 80, height: 80)
                .overlay(
                    Circle()
                        .stroke(Color.purple.opacity(0.5), lineWidth: 2)
                )
        }
        .frame(height: 220)
    }
}

struct ChromagramBar: View {
    let value: Double
    let angle: Double
    let note: String
    let isActive: Bool

    var body: some View {
        GeometryReader { geometry in
            let center = CGPoint(x: geometry.size.width / 2, y: geometry.size.height / 2)
            let innerRadius: CGFloat = 50
            let maxBarLength: CGFloat = 60
            let normalizedValue = CGFloat(min(max(value, 0), 1))
            let barLength = normalizedValue * maxBarLength

            ZStack {
                // Bar
                Path { path in
                    let angleRad = (angle - 90) * .pi / 180
                    let startPoint = CGPoint(
                        x: center.x + cos(angleRad) * innerRadius,
                        y: center.y + sin(angleRad) * innerRadius
                    )
                    let endPoint = CGPoint(
                        x: center.x + cos(angleRad) * (innerRadius + barLength),
                        y: center.y + sin(angleRad) * (innerRadius + barLength)
                    )

                    path.move(to: startPoint)
                    path.addLine(to: endPoint)
                }
                .stroke(
                    LinearGradient(
                        colors: isActive ?
                            [.purple, .pink] :
                            [.purple.opacity(0.4), .pink.opacity(0.2)],
                        startPoint: .center,
                        endPoint: .topTrailing
                    ),
                    style: StrokeStyle(lineWidth: 8, lineCap: .round)
                )
                .shadow(color: isActive ? .purple.opacity(0.6) : .clear, radius: 8)

                // Note label
                Text(note)
                    .font(.system(size: 10, weight: isActive ? .bold : .regular, design: .rounded))
                    .foregroundColor(isActive ? .white : .white.opacity(0.5))
                    .position(
                        x: center.x + cos((angle - 90) * .pi / 180) * (innerRadius + maxBarLength + 15),
                        y: center.y + sin((angle - 90) * .pi / 180) * (innerRadius + maxBarLength + 15)
                    )
            }
        }
        .frame(width: 220, height: 220)
    }
}

#Preview {
    KeyVisualization(
        chromagramData: [0.8, 0.3, 0.5, 0.2, 0.6, 0.4, 0.3, 0.7, 0.4, 0.5, 0.3, 0.4],
        currentKey: "C"
    )
    .padding()
    .background(Color.black)
}
