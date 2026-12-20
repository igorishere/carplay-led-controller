struct LedChange {
    var color: RGB?
    var brightness: UInt8?
    var isOn: Bool?

    var commands: [LedCommand] {
        var result: [LedCommand] = []
        if let isOn { result.append(isOn ? .on : .off) }
        if let color { result.append(.color(color.red, color.green, color.blue)) }
        if let brightness { result.append(.brightness(brightness)) }
        return result
    }

    func applied(to settings: StripSettings) -> StripSettings {
        var updated = settings
        if let color { updated.color = color }
        if let brightness { updated.brightness = brightness }
        if let isOn { updated.isOn = isOn }
        return updated
    }
}
