import SwiftUI

struct PendingStripRow: View {
    let strip: DiscoveredStrip
    private let leds = LedManager.shared

    var body: some View {
        HStack {
            Text(strip.name)
            Spacer()
            Button("Não conectar") { leds.dismiss(strip) }
                .buttonStyle(.bordered)
            Button("Conectar") { leds.accept(strip) }
                .buttonStyle(.borderedProminent)
        }
    }
}
