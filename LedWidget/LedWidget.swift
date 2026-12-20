import WidgetKit
import SwiftUI

struct LedWidget: Widget {
    let kind: String = "LedWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: LedTimelineProvider()) { entry in
            LedWidgetEntryView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Fitas de LED")
        .description("Aplica as 3 cores recentes na fita ou grupo escolhido.")
        .supportedFamilies([.systemSmall])
    }
}

#Preview(as: .systemSmall) {
    LedWidget()
} timeline: {
    LedEntry.sample
}
