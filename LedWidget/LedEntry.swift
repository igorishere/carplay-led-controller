import WidgetKit
import SwiftUI

struct LedEntry: TimelineEntry {
    let date: Date
    let colors: [RGB]
    let target: NamedTarget?

    static var current: LedEntry {
        LedEntry(date: .now, colors: WidgetState.recentColors, target: WidgetState.selectedTarget)
    }

    static let sample = LedEntry(
        date: .now,
        colors: [RGB(red: 255, green: 0, blue: 0), RGB(red: 0, green: 255, blue: 0), RGB(red: 0, green: 0, blue: 255)],
        target: NamedTarget(target: .group(UUID()), name: "Meu grupo (Grupo)")
    )
}
