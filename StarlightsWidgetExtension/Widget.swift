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

struct QuoteWidgetView: View {
    let entry: QuoteEntry
    let style: QuoteWidgetStyle

    var body: some View {
        let settings = WidgetSettings.load(for: style)
        VStack(alignment: .trailing, spacing: 0) {
            Text("\u{202B}\(entry.text)\u{202C}")
                .environment(\.layoutDirection, .rightToLeft)
                .font(.system(size: settings.fontSize, weight: .medium, design: .rounded))
                .foregroundStyle(Color(hex: settings.textColor))
                .multilineTextAlignment(.trailing)
                .lineSpacing(settings.lineSpacing)
                .lineLimit(nil)
                .allowsTightening(false)
                .minimumScaleFactor(0.55)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .trailing)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .trailing)
        .padding(settings.padding)
        .environment(\.layoutDirection, .rightToLeft)
        .containerBackground(Color(hex: settings.backgroundColor), for: .widget)
    }
}

struct StarlightsLightWidget: Widget {
    let kind = "StarlightsQuoteWidgetLight"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: QuoteProvider()) { entry in
            QuoteWidgetView(entry: entry, style: .light)
        }
        .configurationDisplayName("استارلایتس · سفید")
        .description("ویجت با ظاهر قابل تنظیم")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

struct StarlightsDarkWidget: Widget {
    let kind = "StarlightsQuoteWidgetDark"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: QuoteProvider()) { entry in
            QuoteWidgetView(entry: entry, style: .dark)
        }
        .configurationDisplayName("استارلایتس · مشکی")
        .description("ویجت با ظاهر قابل تنظیم")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

@main
struct StarlightsWidgetBundle: WidgetBundle {
    var body: some Widget {
        StarlightsLightWidget()
        StarlightsDarkWidget()
    }
}
