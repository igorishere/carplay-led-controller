import SwiftUI
import UIKit

extension RGB {
    var color: Color {
        Color(red: Double(red) / 255, green: Double(green) / 255, blue: Double(blue) / 255)
    }

    var hue: Double {
        var hue: CGFloat = 0
        UIColor(color).getHue(&hue, saturation: nil, brightness: nil, alpha: nil)
        return hue
    }

    init(hue: Double) {
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0
        UIColor(hue: hue, saturation: 1, brightness: 1, alpha: 1).getRed(&red, green: &green, blue: &blue, alpha: nil)
        self.init(red: UInt8((red * 255).rounded()), green: UInt8((green * 255).rounded()), blue: UInt8((blue * 255).rounded()))
    }
}
