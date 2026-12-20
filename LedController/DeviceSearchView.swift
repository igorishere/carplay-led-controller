import SwiftUI

struct DeviceSearchView: View {
    private let leds = LedManager.shared
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(leds.nearby) { strip in
                        HStack {
                            Text(strip.name)
                            if isConnected(strip) {
                                Text("(já conectada)").foregroundStyle(.secondary)
                            }
                            Spacer()
                            if !isConnected(strip) {
                                Button("Conectar") { leds.accept(strip) }
                                    .buttonStyle(.borderedProminent)
                            }
                        }
                    }
                } footer: {
                    HStack(spacing: 8) {
                        ProgressView()
                        Text("Procurando fitas próximas…")
                    }
                }
            }
            .navigationTitle("Adicionar Dispositivo")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                Button("OK") { dismiss() }
            }
            .onAppear { leds.searchNearby() }
        }
    }

    private func isConnected(_ strip: DiscoveredStrip) -> Bool {
        leds.strips.contains { $0.id == strip.id && $0.isEnabled }
    }
}
