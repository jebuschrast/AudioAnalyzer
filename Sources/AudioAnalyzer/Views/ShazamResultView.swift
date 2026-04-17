import SwiftUI
import ShazamKit

struct ShazamResultView: View {
    let song: SHMatchedMediaItem?
    let isEnabled: Bool
    let onToggle: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            // Header with toggle
            HStack {
                Image(systemName: "waveform.circle.fill")
                    .foregroundStyle(
                        LinearGradient(
                            colors: isEnabled ? [.orange, .red] : [.gray, .gray.opacity(0.6)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                Text("MUSIC RECOGNITION")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.secondary)

                Spacer()

                Toggle("", isOn: Binding(
                    get: { isEnabled },
                    set: { _ in onToggle() }
                ))
                .labelsHidden()
            }

            if isEnabled {
                if let song = song {
                    // Song info with album art
                    HStack(spacing: 16) {
                        // Album artwork
                        AsyncImage(url: song.artworkURL) { phase in
                            switch phase {
                            case .empty:
                                ProgressView()
                                    .frame(width: 80, height: 80)
                            case .success(let image):
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(width: 80, height: 80)
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                                    .shadow(color: .black.opacity(0.3), radius: 8)
                            case .failure(_):
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(
                                        LinearGradient(
                                            colors: [.orange.opacity(0.3), .red.opacity(0.3)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(width: 80, height: 80)
                                    .overlay(
                                        Image(systemName: "music.note")
                                            .font(.largeTitle)
                                            .foregroundColor(.white.opacity(0.5))
                                    )
                            @unknown default:
                                EmptyView()
                            }
                        }

                        // Song details
                        VStack(alignment: .leading, spacing: 6) {
                            Text(song.title ?? "Unknown Title")
                                .font(.headline)
                                .fontWeight(.bold)
                                .foregroundColor(.primary)
                                .lineLimit(2)

                            Text(song.artist ?? "Unknown Artist")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .lineLimit(1)

                            if !song.genres.isEmpty {
                                Text(song.genres.joined(separator: ", "))
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                    .lineLimit(1)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    // Action buttons
                    HStack(spacing: 12) {
                        if let appleMusicURL = song.appleMusicURL {
                            Link(destination: appleMusicURL) {
                                HStack {
                                    Image(systemName: "applelogo")
                                    Text("Apple Music")
                                        .font(.subheadline)
                                        .fontWeight(.medium)
                                }
                                .foregroundColor(.white)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 10)
                                .background(
                                    LinearGradient(
                                        colors: [.pink, .red],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .cornerRadius(10)
                            }
                        }

                        if let shazamURL = song.shazamURL {
                            Link(destination: shazamURL) {
                                HStack {
                                    Image(systemName: "waveform")
                                    Text("Shazam")
                                        .font(.subheadline)
                                        .fontWeight(.medium)
                                }
                                .foregroundColor(.white)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 10)
                                .background(
                                    LinearGradient(
                                        colors: [.blue, .cyan],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .cornerRadius(10)
                            }
                        }
                    }
                } else {
                    // Listening animation
                    VStack(spacing: 16) {
                        ZStack {
                            ForEach(0..<3, id: \.self) { index in
                                Circle()
                                    .stroke(
                                        LinearGradient(
                                            colors: [.orange.opacity(0.6), .red.opacity(0.3)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        ),
                                        lineWidth: 2
                                    )
                                    .frame(width: 60 + CGFloat(index * 20), height: 60 + CGFloat(index * 20))
                                    .scaleEffect(1.0 + Double(index) * 0.2)
                                    .opacity(0.8)
                                    .animation(
                                        .easeInOut(duration: 1.5)
                                        .repeatForever()
                                        .delay(Double(index) * 0.2),
                                        value: isEnabled
                                    )
                            }

                            Image(systemName: "waveform")
                                .font(.system(size: 32))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.orange, .red],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        }
                        .frame(height: 120)

                        Text("Listening...")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
            } else {
                // Disabled state
                VStack(spacing: 12) {
                    Image(systemName: "waveform.slash")
                        .font(.system(size: 32))
                        .foregroundColor(.gray.opacity(0.5))

                    Text("Music recognition disabled")
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                    Text("Enable to identify songs playing nearby")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.vertical, 20)
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color(.systemBackground))
                .shadow(color: isEnabled ? Color.orange.opacity(0.2) : Color.gray.opacity(0.1), radius: 20, x: 0, y: 10)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(
                    LinearGradient(
                        colors: isEnabled ?
                            [.orange.opacity(0.3), .red.opacity(0.1)] :
                            [.gray.opacity(0.2), .gray.opacity(0.1)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
    }
}

#Preview {
    VStack(spacing: 20) {
        ShazamResultView(song: nil, isEnabled: true, onToggle: {})
        ShazamResultView(song: nil, isEnabled: false, onToggle: {})
    }
    .padding()
    .background(Color(.systemGroupedBackground))
}
