import SwiftUI
import ClockKit

struct ComplicationController {
    // Complication data provider
    static func getComplicationDescriptors() -> [CLKComplicationDescriptor] {
        return [
            CLKComplicationDescriptor(
                identifier: "BPM",
                displayName: "BPM Monitor",
                supportedFamilies: [
                    .modularSmall,
                    .circularSmall,
                    .graphicCircular,
                    .graphicCorner,
                    .graphicRectangular
                ]
            ),
            CLKComplicationDescriptor(
                identifier: "SPL",
                displayName: "Sound Level",
                supportedFamilies: [
                    .modularSmall,
                    .circularSmall,
                    .graphicCircular,
                    .graphicCorner,
                    .graphicRectangular
                ]
            )
        ]
    }
}

// MARK: - Complication Views
struct BPMComplicationView: View {
    let bpm: Double

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [.cyan, .blue],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            VStack(spacing: 2) {
                Text(bpm > 0 ? String(format: "%.0f", bpm) : "—")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(.white)

                Text("BPM")
                    .font(.system(size: 8))
                    .foregroundColor(.white.opacity(0.8))
            }
        }
    }
}

struct SPLComplicationView: View {
    let spl: Double

    private var splColor: Color {
        switch spl {
        case 0..<40: return .green
        case 40..<70: return .yellow
        case 70..<90: return .orange
        default: return .red
        }
    }

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [splColor, splColor.opacity(0.8)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            VStack(spacing: 2) {
                Text(spl > 0 ? String(format: "%.0f", spl) : "—")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(.white)

                Text("dB")
                    .font(.system(size: 8))
                    .foregroundColor(.white.opacity(0.8))
            }
        }
    }
}

// MARK: - Widget Bundle
@available(watchOS 9.0, *)
struct AudioAnalyzerWidgets: Widget {
    let kind: String = "AudioAnalyzerWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: AudioAnalyzerTimelineProvider()) { entry in
            AudioAnalyzerWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Audio Analyzer")
        .description("Quick view of BPM and sound level")
        .supportedFamilies([
            .accessoryCircular,
            .accessoryRectangular,
            .accessoryCorner
        ])
    }
}

struct AudioAnalyzerTimelineProvider: TimelineProvider {
    typealias Entry = AudioAnalyzerEntry

    func placeholder(in context: Context) -> AudioAnalyzerEntry {
        AudioAnalyzerEntry(date: Date(), bpm: 120, spl: 65)
    }

    func getSnapshot(in context: Context, completion: @escaping (AudioAnalyzerEntry) -> Void) {
        let entry = AudioAnalyzerEntry(date: Date(), bpm: 120, spl: 65)
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<AudioAnalyzerEntry>) -> Void) {
        // For now, static data. In production, fetch from app data or background tasks
        let currentDate = Date()
        let entry = AudioAnalyzerEntry(date: currentDate, bpm: 0, spl: 0)

        let timeline = Timeline(entries: [entry], policy: .atEnd)
        completion(timeline)
    }
}

struct AudioAnalyzerEntry: TimelineEntry {
    let date: Date
    let bpm: Double
    let spl: Double
}

struct AudioAnalyzerWidgetEntryView: View {
    let entry: AudioAnalyzerEntry

    @Environment(\.widgetFamily) var family

    var body: some View {
        switch family {
        case .accessoryCircular:
            BPMComplicationView(bpm: entry.bpm)
        case .accessoryRectangular:
            HStack(spacing: 12) {
                VStack(alignment: .leading) {
                    Text("BPM")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    Text(entry.bpm > 0 ? String(format: "%.0f", entry.bpm) : "—")
                        .font(.title3)
                        .fontWeight(.bold)
                }

                Divider()

                VStack(alignment: .leading) {
                    Text("dB")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    Text(entry.spl > 0 ? String(format: "%.0f", entry.spl) : "—")
                        .font(.title3)
                        .fontWeight(.bold)
                }
            }
        case .accessoryCorner:
            Text(entry.bpm > 0 ? String(format: "%.0f BPM", entry.bpm) : "—")
                .font(.caption)
                .fontWeight(.bold)
        default:
            EmptyView()
        }
    }
}

#Preview {
    BPMComplicationView(bpm: 120)
        .frame(width: 60, height: 60)
}
