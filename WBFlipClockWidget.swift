import WidgetKit
import SwiftUI

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> SimpleEntry {
        SimpleEntry(date: Date())
    }

    func getSnapshot(in context: Context, completion: @escaping (SimpleEntry) -> Void) {
        completion(SimpleEntry(date: Date()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<SimpleEntry>) -> Void) {
        let now = Date()
        let start = Date(timeIntervalSince1970: floor(now.timeIntervalSince1970) + 1)
        var entries: [SimpleEntry] = []
        for offset in 0..<180 {
            entries.append(SimpleEntry(date: start.addingTimeInterval(Double(offset))))
        }
        completion(Timeline(entries: entries, policy: .atEnd))
    }
}

struct SimpleEntry: TimelineEntry {
    let date: Date
}

struct WBFlipClockWidgetEntryView: View {
    @Environment(\.widgetFamily) private var family
    var entry: Provider.Entry

    private var isCompact: Bool {
        family == .systemSmall
    }

    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            let height = geo.size.height
            let inset = max(6, min(width, height) * 0.045)
            let boardWidth = width - inset * 2
            let boardHeight = height - inset * 2

            ZStack {
                ClockBoard(date: entry.date, compact: isCompact)
                    .frame(width: boardWidth, height: boardHeight)
            }
            .frame(width: width, height: height)
        }
        .containerBackground(for: .widget) {
            Color.clear
        }
    }
}

private struct ClockBoard: View {
    let date: Date
    let compact: Bool

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let text = timeString(date, compact: compact)
            let tokens = Array(text)
            let colonCount = compact ? 1 : 2
            let digitCount = compact ? 4 : 6
            let gap = max(2, h * 0.022)
            let colonWidth = max(6, h * 0.075)
            let available = w - CGFloat(colonCount) * colonWidth - CGFloat(tokens.count - 1) * gap
            let digitWidth = available / CGFloat(digitCount)
            let digitHeight = h * 0.86

            HStack(spacing: gap) {
                ForEach(tokens.indices, id: \.self) { index in
                    let ch = tokens[index]
                    if ch == ":" {
                        ColonView(width: colonWidth, height: digitHeight)
                    } else {
                        FlipDigit(character: ch, width: digitWidth, height: digitHeight)
                    }
                }
            }
            .frame(width: w, height: h)
        }
    }

    private func timeString(_ date: Date, compact: Bool) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = compact ? "HH:mm" : "HH:mm:ss"
        return formatter.string(from: date)
    }
}

private struct FlipDigit: View {
    let character: Character
    let width: CGFloat
    let height: CGFloat

    private var text: String {
        String(character)
    }

    var body: some View {
        VStack(spacing: 0) {
            ZStack(alignment: .top) {
                plate(topHalf: true)
                digitText
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            }
            .frame(height: height / 2)
            .clipped()

            Rectangle()
                .fill(Color(red: 0.42, green: 0.44, blue: 0.48))
                .frame(height: max(1, height * 0.016))

            ZStack(alignment: .bottom) {
                plate(topHalf: false)
                digitText
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            }
            .frame(height: height / 2)
            .clipped()
        }
        .frame(width: width, height: height)
        .clipShape(RoundedRectangle(cornerRadius: min(width, height) * 0.09))
        .shadow(color: .black.opacity(0.22), radius: 2, x: 0, y: 1)
    }

    private var digitText: some View {
        Text(text)
            .font(.system(size: min(height * 0.62, width * 1.55), weight: .bold, design: .monospaced))
            .minimumScaleFactor(0.7)
            .foregroundColor(Color(red: 0.08, green: 0.09, blue: 0.11))
    }

    private func plate(topHalf: Bool) -> some View {
        RoundedRectangle(cornerRadius: min(width, height) * 0.09)
            .fill(topHalf
                  ? Color(red: 0.99, green: 0.99, blue: 1.0)
                  : Color(red: 0.92, green: 0.93, blue: 0.95))
    }
}

private struct ColonView: View {
    let width: CGFloat
    let height: CGFloat

    var body: some View {
        VStack(spacing: height * 0.22) {
            Circle()
                .fill(Color(red: 0.08, green: 0.09, blue: 0.11))
                .frame(width: width * 0.62, height: width * 0.62)
            Circle()
                .fill(Color(red: 0.08, green: 0.09, blue: 0.11))
                .frame(width: width * 0.62, height: width * 0.62)
        }
        .frame(width: width, height: height)
    }
}

@main
struct WBFlipClockWidget: Widget {
    let kind: String = "WBFlipClockWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            WBFlipClockWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("WB 翻页时钟")
        .description("白底黑字机械翻页时钟，无外边框。")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
