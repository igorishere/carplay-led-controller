import SwiftUI

struct ContentView: View {
    private let leds = LedManager.shared

    private let colors: [(name: String, color: Color, rgb: (UInt8, UInt8, UInt8))] = [
        ("Vermelho", .red, (255, 0, 0)),
        ("Verde", .green, (0, 255, 0)),
        ("Azul", .blue, (0, 0, 255)),
    ]

    var body: some View {
        VStack(spacing: 24) {
            Text(leds.status)
                .font(.headline)

            ForEach(leds.strips) { strip in
                Label(strip.name, systemImage: strip.isReady ? "checkmark.circle.fill" : "hourglass")
                    .foregroundStyle(strip.isReady ? .green : .secondary)
            }

            ForEach(colors, id: \.name) { item in
                Button(item.name) {
                    leds.setColor(red: item.rgb.0, green: item.rgb.1, blue: item.rgb.2)
                }
                .buttonStyle(.borderedProminent)
                .tint(item.color)
                .controlSize(.large)
            }

            HStack {
                Button("Ligar") { leds.powerOn() }
                Button("Desligar") { leds.powerOff() }
            }
            .buttonStyle(.bordered)
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
