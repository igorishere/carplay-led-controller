import SwiftUI

struct ColorWheel: View {
    let color: RGB
    let onSelect: (RGB) -> Void

    @State private var draggingHue: Double?

    private let ringWidth: CGFloat = 0.26

    var body: some View {
        GeometryReader { proxy in
            let size = min(proxy.size.width, proxy.size.height)
            let radius = size / 2
            let ringRadius = radius * (1 - ringWidth / 2)
            let hue = draggingHue ?? color.hue
            let angle = -hue * 2 * .pi

            ZStack {
                Circle()
                    .strokeBorder(Self.gradient, lineWidth: size * ringWidth / 2)
                Circle()
                    .fill(previewColor.color)
                    .frame(width: size * 0.24, height: size * 0.24)
                    .shadow(color: previewColor.color.opacity(0.8), radius: 16)
                Circle()
                    .stroke(.white, lineWidth: 3)
                    .frame(width: size * 0.1, height: size * 0.1)
                    .offset(x: cos(angle) * ringRadius, y: sin(angle) * ringRadius)
            }
            .frame(width: size, height: size)
            .contentShape(Circle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { draggingHue = Self.hue(at: $0.location, center: CGPoint(x: radius, y: radius)) }
                    .onEnded { value in
                        let hue = Self.hue(at: value.location, center: CGPoint(x: radius, y: radius))
                        draggingHue = nil
                        onSelect(RGB(hue: hue))
                    }
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .aspectRatio(1, contentMode: .fit)
    }

    private var previewColor: RGB {
        draggingHue.map(RGB.init(hue:)) ?? color
    }

    private static let gradient = AngularGradient(
        colors: stride(from: 0.0, through: 1.0, by: 1.0 / 12).map { Color(hue: (1 - $0).truncatingRemainder(dividingBy: 1), saturation: 1, brightness: 1) },
        center: .center
    )

    private static func hue(at location: CGPoint, center: CGPoint) -> Double {
        let angle = atan2(location.y - center.y, location.x - center.x)
        let hue = -angle / (2 * .pi)
        return hue < 0 ? hue + 1 : hue
    }
}
