import SwiftUI

struct StripRow: View {
    let strip: KnownStrip
    private let leds = LedManager.shared

    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(strip.name)
                Text(connectionText).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Toggle("Conexão", isOn: Binding(
                get: { strip.isEnabled },
                set: { leds.setEnabled($0, for: strip.id) }
            ))
            .labelsHidden()
            PowerButton(isOn: leds.settings(for: strip.id).isOn) {
                leds.togglePower(.strip(strip.id))
            }
            .disabled(!strip.isEnabled)
        }
    }

    private var connectionText: String {
        if !strip.isEnabled { return "Desconectada" }
        return leds.isReady(strip.id) ? "Conectada" : "Conectando…"
    }
}
