import SwiftUI

struct PowerButton: View {
    enum Size {
        case regular, large

        var diameter: CGFloat {
            switch self {
            case .regular: 40
            case .large: 64
            }
        }

        var font: Font {
            switch self {
            case .regular: .body.weight(.semibold)
            case .large: .title2.weight(.semibold)
            }
        }
    }

    var size: Size = .regular
    let isOn: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "power")
                .font(size.font)
                .frame(width: size.diameter, height: size.diameter)
                .background(isOn ? Color.primary : Theme.control, in: Circle())
                .foregroundStyle(isOn ? Color(.systemBackground) : .secondary)
        }
        .buttonStyle(.borderless)
    }
}
