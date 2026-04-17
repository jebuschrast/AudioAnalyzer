import SwiftUI

struct BPMVisualization: View {
    let waveformData: [Float]
    let beatPulse: Bool

    var body: some View {
        ZStack {
            // Animated background rings
            ForEach(0..<3, id: \.self) { index in
                Circle()
                    .stroke(
                        LinearGradient(
                            colors: [.blue.opacity(0.6), .cyan.opacity(0.3)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 2
                    )
                    .scaleEffect(beatPulse ? 1.3 + Double(index) * 0.2 : 1.0)
                    .opacity(beatPulse ? 0.0 : 0.6)
                    .animation(
                        .easeOut(duration: 0.5)
                        .delay(Double(index) * 0.1),
                        value: beatPulse
                    )
            }

            // Central beat indicator
            Circle()
                .fill(
                    RadialGradient(
                        colors: [.cyan, .blue],
                        center: .center,
                        startRadius: 5,
                        endRadius: 50
                    )
                )
                .frame(width: 80, height: 80)
                .scaleEffect(beatPulse ? 1.2 : 1.0)
                .shadow(color: .cyan.opacity(0.6), radius: beatPulse ? 20 : 10)
                .animation(.spring(response: 0.3, dampingFraction: 0.6), value: beatPulse)

            // Circular waveform
            CircularWaveform(data: waveformData)
                .stroke(
                    LinearGradient(
                        colors: [.blue, .cyan, .blue],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round)
                )
                .frame(width: 140, height: 140)
        }
        .frame(height: 200)
    }
}

struct CircularWaveform: Shape {
    let data: [Float]

    func path(in rect: CGRect) -> Path {
        var path = Path()

        let center = CGPoint(x: rect.midX, y: rect.midY)
        let baseRadius = min(rect.width, rect.height) / 2

        guard !data.isEmpty else { return path }

        let angleStep = (2 * .pi) / Double(data.count)

        for (index, value) in data.enumerated() {
            let angle = Double(index) * angleStep - .pi / 2
            let normalizedValue = abs(value)
            let amplitude = CGFloat(normalizedValue) * 30
            let radius = baseRadius + amplitude

            let x = center.x + cos(angle) * radius
            let y = center.y + sin(angle) * radius

            if index == 0 {
                path.move(to: CGPoint(x: x, y: y))
            } else {
                path.addLine(to: CGPoint(x: x, y: y))
            }
        }

        path.closeSubpath()
        return path
    }
}

#Preview {
    BPMVisualization(
        waveformData: (0..<100).map { _ in Float.random(in: -0.5...0.5) },
        beatPulse: true
    )
    .padding()
    .background(Color.black)
}
