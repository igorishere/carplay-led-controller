import SwiftUI

struct ColorSwatch: View {
    let color: RGB
    var size: CGFloat

    var body: some View {
        Circle()
            .fill(color.color)
            .overlay(Circle().stroke(.secondary.opacity(0.5)))
            .frame(width: size, height: size)
    }
}
