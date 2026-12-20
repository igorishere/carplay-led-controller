import WidgetKit

struct LedTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> LedEntry { .sample }

    func getSnapshot(in context: Context, completion: @escaping (LedEntry) -> ()) {
        completion(context.isPreview ? .sample : .current)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<LedEntry>) -> ()) {
        completion(Timeline(entries: [.current], policy: .never))
    }
}
