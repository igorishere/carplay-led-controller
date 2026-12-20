import SwiftUI

struct BrightnessBar: View {
    var title: String?
    let value: UInt8
    let onChange: (UInt8) -> Void

    var body: some View {
        GeometryReader { proxy in
            let fraction = CGFloat(value) / 100
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 16).fill(Theme.card)
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(.systemGray4))
                    .frame(width: proxy.size.width * fraction)
                HStack(spacing: 12) {
                    Image(systemName: "sun.max")
                    if let title { Text(title).lineLimit(1) }
                    Text("\(value)%").monospacedDigit()
                }
                .padding(.horizontal, 20)
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0).onChanged { drag in
                    let percent = UInt8((min(max(drag.location.x / proxy.size.width, 0), 1) * 100).rounded())
                    if percent != value { onChange(percent) }
                }
            )
        }
        .frame(height: 52)
    }
}
