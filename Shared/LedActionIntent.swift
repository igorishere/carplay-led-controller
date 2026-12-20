import AppIntents

struct LedActionIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Aplicar cor"
    static let isDiscoverable = false

    @Parameter(title: "Alvo") var target: String
    @Parameter(title: "Vermelho") var red: Int
    @Parameter(title: "Verde") var green: Int
    @Parameter(title: "Azul") var blue: Int

    init() {}
    init(target: LedTarget, color: RGB) {
        self.target = target.rawValue
        red = Int(color.red)
        green = Int(color.green)
        blue = Int(color.blue)
    }

    @MainActor
    func perform() async throws -> some IntentResult {
        guard let ledTarget = LedTarget(rawValue: target) else { return .result() }
        let color = RGB(red: UInt8(clamping: red), green: UInt8(clamping: green), blue: UInt8(clamping: blue))
        await LedManager.shared.applyAndWait(LedChange(color: color), to: ledTarget)
        return .result()
    }
}
