import SwiftUI
import WidgetKit

enum WidgetKind {
    static let crossword = "CrosswordWidget"
}

struct CrosswordEntry: TimelineEntry {
    let date: Date
    let snapshot: GameSnapshot
}

struct CrosswordProvider: TimelineProvider {
    func placeholder(in context: Context) -> CrosswordEntry {
        CrosswordEntry(date: Date(), snapshot: GameStore.placeholderSnapshot())
    }

    func getSnapshot(in context: Context, completion: @escaping (CrosswordEntry) -> Void) {
        completion(CrosswordEntry(date: Date(), snapshot: GameStore.snapshot()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<CrosswordEntry>) -> Void) {
        // Every button interaction guarantees a timeline reload, so no periodic refresh is needed.
        let entry = CrosswordEntry(date: Date(), snapshot: GameStore.snapshot())
        completion(Timeline(entries: [entry], policy: .never))
    }
}

struct CrosswordWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: WidgetKind.crossword, provider: CrosswordProvider()) { entry in
            CrosswordWidgetView(entry: entry)
        }
        .configurationDisplayName("Кроссворд")
        .description("Решайте мини-кроссворд прямо на экране «Домой».")
        .supportedFamilies([.systemLarge])
        .contentMarginsDisabled()
    }
}
