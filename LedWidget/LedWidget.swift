import WidgetKit
import SwiftUI
import AppIntents

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> SimpleEntry { SimpleEntry(date: .now) }

    func getSnapshot(in context: Context, completion: @escaping (SimpleEntry) -> ()) {
        completion(SimpleEntry(date: .now))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<SimpleEntry>) -> ()) {
        completion(Timeline(entries: [SimpleEntry(date: .now)], policy: .never))
    }
}

struct SimpleEntry: TimelineEntry {
    let date: Date
}

struct LedWidgetEntryView: View {
    var entry: Provider.Entry

    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                colorButton(.red, .red)
                colorButton(.green, .green)
                colorButton(.blue, .blue)
            }
            HStack(spacing: 10) {
                powerButton(.on, "lightbulb.fill")
                powerButton(.off, "lightbulb.slash")
            }
        }
    }

    private func colorButton(_ action: LedAction, _ color: Color) -> some View {
        ledButton(action) {
            Circle().fill(color).frame(width: 36, height: 36)
        }
        .buttonStyle(.plain)
    }

    private func powerButton(_ action: LedAction, _ symbol: String) -> some View {
        ledButton(action) {
            Image(systemName: symbol)
                .font(.title3)
                .frame(width: 52, height: 36)
        }
        .buttonStyle(.bordered)
    }

    @ViewBuilder
    private func ledButton(_ action: LedAction, @ViewBuilder label: () -> some View) -> some View {
        if LedIntentMode.runInWidgetProcess {
            Button(intent: LedWidgetActionIntent(action: action), label: label)
        } else {
            Button(intent: LedActionIntent(action: action), label: label)
        }
    }
}

struct LedWidget: Widget {
    let kind: String = "LedWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            LedWidgetEntryView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Fitas de LED")
        .description("Troca a cor das fitas do carro.")
        .supportedFamilies([.systemSmall])
    }
}

#Preview(as: .systemSmall) {
    LedWidget()
} timeline: {
    SimpleEntry(date: .now)
}
