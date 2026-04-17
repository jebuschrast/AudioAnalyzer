import SwiftUI

struct SPLVisualization: View {
    let spectrumData: [Float]
    let spl: Double

    var body: some View {
        VStack(spacing: 0) {
            // Frequency bars
            HStack(alignment: .bottom, spacing: 2) {
                ForEach(0..<spectrumData.count, id: \.self) { index in
                    SpectrumBar(
                        value: spectrumData[index],
                        color: colorForFrequency(index: index)
                    )
                }
            }
            .frame(height: 120)
            .padding(.horizontal, 8)

            // Waveform overlay
            WaveformShape(data: Array(spectrumData.prefix(32)))
                .stroke(
                    LinearGradient(
                        colors: splColors(),
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round)
                )
                .frame(height: 60)
                .padding(.horizontal, 8)
        }
    }

    private func colorForFrequency(index: Int) -> Color {
        let normalizedIndex = Double(index) / Double(spectrumData.count)

        switch normalizedIndex {
        case 0..<0.25:
            return .red
        case 0.25..<0.5:
            return .orange
        case 0.5..<0.75:
            return .yellow
        default:
            return .green
        }
    }

    private func splColors() -> [Color] {
        switch spl {
        case 0..<40:
            return [.green, .green.opacity(0.5)]
        case 40..<70:
            return [.yellow, .green]
        case 70..<90:
            return [.orange, .yellow]
        default:
            return [.red, .orange]
        }
    }
}

struct SpectrumBar: View {
    let value: Float
    let color: Color

    var body: some View {
        GeometryReader { geometry in
            let normalizedValue = CGFloat(min(max(value / 100000.0, 0), 1))
            let barHeight = normalizedValue * geometry.size.height

            VStack {
                Spacer()

                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [color.opacity(0.8), color],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(height: max(barHeight, 2))
                    .cornerRadius(2)
                    .shadow(color: color.opacity(0.5), radius: 2)
            }
        }
    }
}

struct WaveformShape: Shape {
    let data: [Float]

    func path(in rect: CGRect) -> Path {
        var path = Path()

        guard !data.isEmpty else { return path }

        let stepX = rect.width / CGFloat(data.count - 1)
        let midY = rect.midY

        for (index, value) in data.enumerated() {
            let x = CGFloat(index) * stepX
            let normalizedValue = CGFloat(value / 100000.0)
            let y = midY - (normalizedValue * rect.height / 2)

            if index == 0 {
                path.move(to: CGPoint(x: x, y: y))
            } else {
                path.addLine(to: CGPoint(x: x, y: y))
            }
        }

        // Mirror for bottom half
        for (index, value) in data.enumerated().reversed() {
            let x = CGFloat(index) * stepX
            let normalizedValue = CGFloat(value / 100000.0)
            let y = midY + (normalizedValue * rect.height / 2)

            path.addLine(to: CGPoint(x: x, y: y))
        }

        path.closeSubpath()
        return path
    }
}

#Preview {
    SPLVisualization(
        spectrumData: (0..<64).map { _ in Float.random(in: 0...50000) },
        spl: 75.5
    )
    .padding()
    .background(Color.black)
}
