import SwiftUI

struct KeyView: View {
    let key: String
    let chromagramData: [Double]

    var body: some View {
        VStack(spacing: 16) {
            // Header
            HStack {
                Image(systemName: "music.note.list")
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.purple, .pink],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                Text("MUSICAL KEY")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.secondary)
                Spacer()
            }

            // Visualization
            KeyVisualization(chromagramData: chromagramData, currentKey: key)

            // Key Display
            HStack(spacing: 12) {
                Text(key)
                    .font(.system(size: 56, weight: .bold, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.purple, .pink],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .contentTransition(.interpolate)

                if key != "—" {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(key.contains("m") ? "minor" : "major")
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color(.systemBackground))
                .shadow(color: .purple.opacity(0.2), radius: 20, x: 0, y: 10)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(
                    LinearGradient(
                        colors: [.purple.opacity(0.3), .pink.opacity(0.1)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
    }
}

#Preview {
    KeyView(
        key: "C",
        chromagramData: [0.8, 0.3, 0.5, 0.2, 0.6, 0.4, 0.3, 0.7, 0.4, 0.5, 0.3, 0.4]
    )
    .padding()
    .background(Color(.systemGroupedBackground))
}
