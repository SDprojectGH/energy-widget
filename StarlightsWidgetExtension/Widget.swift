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
    @Environment(\.widgetFamily) private var family
    let entry: QuoteEntry

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.08, green: 0.07, blue: 0.17), Color(red: 0.025, green: 0.035, blue: 0.075)], startPoint: .topLeading, endPoint: .bottomTrailing)
            VStack(alignment: .trailing, spacing: 9) {
                HStack {
                    Spacer()
                    Image(systemName: "sparkles")
                        .foregroundStyle(Color(red: 0.77, green: 0.68, blue: 1))
                    Text("STARLIGHTS")
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .tracking(2)
                        .foregroundStyle(.white.opacity(0.65))
                }
                Spacer(minLength: 2)
                Text(entry.text)
                    .font(.system(size: family == .systemSmall ? 14 : 17, weight: .medium, design: .rounded))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.trailing)
                    .lineLimit(family == .systemSmall ? 5 : 8)
                    .minimumScaleFactor(0.75)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                Spacer(minLength: 2)
                Text("starlights.ir")
                    .font(.system(size: 9, weight: .medium))
                    .foregroundStyle(.white.opacity(0.38))
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(14)
        }
        .environment(\.layoutDirection, .rightToLeft)
        .containerBackground(.clear, for: .widget)
    }
}

@main
struct StarlightsWidget: Widget {
    let kind = "StarlightsQuoteWidget"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: QuoteProvider()) { entry in
            QuoteWidgetView(entry: entry)
        }
        .configurationDisplayName("متن روز استارلایتس")
        .description("متن تازه سایت استارلایتس را روی صفحه اصلی ببینید.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
