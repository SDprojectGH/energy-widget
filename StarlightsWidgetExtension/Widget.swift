import WidgetKit
import SwiftUI

struct QuoteEntry: TimelineEntry {
    let date: Date
    let text: String
}

struct QuoteProvider: TimelineProvider {
    func placeholder(in context: Context) -> QuoteEntry {
        QuoteEntry(date: .now, text: "هر روز فرصتی تازه برای شروعی دوباره است.")
    }

    func getSnapshot(in context: Context, completion: @escaping (QuoteEntry) -> Void) {
        completion(QuoteEntry(date: .now, text: "در حال دریافت متن..."))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<QuoteEntry>) -> Void) {
        Task {
            let quote: String
            do {
                quote = try await TextAPI.fetch()
            } catch {
                quote = "برای دریافت متن تازه، اتصال اینترنت را بررسی کنید."
            }
            let entry = QuoteEntry(date: .now, text: quote)
            let next = Calendar.current.date(byAdding: .minute, value: 30, to: .now) ?? .now.addingTimeInterval(1800)
            completion(Timeline(entries: [entry], policy: .after(next)))
        }
    }
}

private enum QuoteWidgetStyle {
    case light
    case dark

    var background: Color { self == .light ? .white : .black }
    var foreground: Color { self == .light ? .black : .white }
    var secondary: Color { self == .light ? .black.opacity(0.42) : .white.opacity(0.48) }
}

struct QuoteWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: QuoteEntry
    let style: QuoteWidgetStyle

    private var quoteFontSize: CGFloat {
        let length = entry.text.count
        switch family {
        case .systemSmall:
            return length > 115 ? 11 : (length > 75 ? 12 : 14)
        case .systemMedium:
            return length > 210 ? 13 : (length > 130 ? 15 : 18)
        default:
            return length > 330 ? 15 : (length > 210 ? 17 : 21)
        }
    }

    var body: some View {
        VStack(alignment: .trailing, spacing: 8) {
            HStack(spacing: 5) {
                Image(systemName: "sparkles")
                Text("STARLIGHTS")
                    .tracking(1.5)
            }
            .font(.system(size: 9, weight: .bold, design: .rounded))
            .foregroundStyle(style.secondary)
            .frame(maxWidth: .infinity, alignment: .trailing)

            Text(entry.text)
                .font(.system(size: quoteFontSize, weight: .medium, design: .rounded))
                .foregroundStyle(style.foreground)
                .multilineTextAlignment(.trailing)
                .lineLimit(nil)
                .allowsTightening(true)
                .minimumScaleFactor(0.35)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)

            Text("starlights.ir")
                .font(.system(size: 8, weight: .medium))
                .foregroundStyle(style.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(family == .systemSmall ? 10 : 14)
        .environment(\.layoutDirection, .rightToLeft)
        .containerBackground(style.background, for: .widget)
    }
}

private struct StarlightsQuoteWidget: Widget {
    let kind: String
    let title: String
    let description: String
    let style: QuoteWidgetStyle

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: QuoteProvider()) { entry in
            QuoteWidgetView(entry: entry, style: style)
        }
        .configurationDisplayName(title)
        .description(description)
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

struct StarlightsLightWidget: Widget {
    var body: some WidgetConfiguration {
        StarlightsQuoteWidget(
            kind: "StarlightsQuoteWidgetLight",
            title: "استارلایتس · سفید",
            description: "ویجت سفید با متن مشکی",
            style: .light
        ).body
    }
}

struct StarlightsDarkWidget: Widget {
    var body: some WidgetConfiguration {
        StarlightsQuoteWidget(
            kind: "StarlightsQuoteWidgetDark",
            title: "استارلایتس · مشکی",
            description: "ویجت مشکی با متن سفید",
            style: .dark
        ).body
    }
}

@main
struct StarlightsWidgetBundle: WidgetBundle {
    var body: some Widget {
        StarlightsLightWidget()
        StarlightsDarkWidget()
    }
}
