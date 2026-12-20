import SwiftUI

struct RGBSliders: View {
    let color: RGB
    let onSelect: (RGB) -> Void

    @State private var red: Double = 0
    @State private var green: Double = 0
    @State private var blue: Double = 0

    var body: some View {
        VStack(spacing: 16) {
            channel("R", value: $red, tint: .red)
            channel("G", value: $green, tint: .green)
            channel("B", value: $blue, tint: .blue)
        }
        .onAppear(perform: sync)
        .onChange(of: color) { sync() }
    }

    private func channel(_ label: String, value: Binding<Double>, tint: Color) -> some View {
        HStack {
            Text(label).font(.headline).frame(width: 20)
            Slider(value: value, in: 0...255, step: 1) { editing in
                guard !editing else { return }
                onSelect(RGB(red: UInt8(red), green: UInt8(green), blue: UInt8(blue)))
            }
            .tint(tint)
            Text("\(Int(value.wrappedValue))").monospacedDigit().frame(width: 36, alignment: .trailing)
        }
    }

    private func sync() {
        red = Double(color.red)
        green = Double(color.green)
        blue = Double(color.blue)
    }
}
