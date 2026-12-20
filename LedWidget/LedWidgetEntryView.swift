import WidgetKit
import SwiftUI
import AppIntents

struct LedWidgetEntryView: View {
    var entry: LedEntry

    var body: some View {
        VStack(spacing: 16) {
            colorsRow
            targetRow
        }
    }

    @ViewBuilder
    private var colorsRow: some View {
        if let target = entry.target, !entry.colors.isEmpty {
            HStack(spacing: 10) {
                ForEach(entry.colors, id: \.self) { color in
                    colorButton(color, target: target.target)
                }
            }
        } else {
            Text(entry.target == nil ? "Nenhuma fita" : "Escolha cores no app")
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
    }

    private var targetRow: some View {
        HStack(spacing: 4) {
            Button(intent: SelectWidgetTargetIntent(offset: -1)) {
                Image(systemName: "chevron.left").frame(width: 24, height: 28)
            }
            Text(entry.target?.name ?? "—")
                .font(.caption.weight(.semibold))
                .lineLimit(2)
                .minimumScaleFactor(0.7)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
            Button(intent: SelectWidgetTargetIntent(offset: 1)) {
                Image(systemName: "chevron.right").frame(width: 24, height: 28)
            }
        }
        .buttonStyle(.plain)
        .disabled(entry.target == nil)
    }

    private func colorButton(_ color: RGB, target: LedTarget) -> some View {
        Button(intent: LedActionIntent(target: target, color: color)) {
            ColorSwatch(color: color, size: 38)
        }
        .buttonStyle(.plain)
    }
}
