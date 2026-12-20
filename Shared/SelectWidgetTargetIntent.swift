import AppIntents

struct SelectWidgetTargetIntent: AppIntent {
    static let title: LocalizedStringResource = "Trocar alvo do widget"
    static let isDiscoverable = false

    @Parameter(title: "Deslocamento") var offset: Int

    init() {}
    init(offset: Int) { self.offset = offset }

    func perform() async throws -> some IntentResult {
        WidgetState.selectTarget(offset: offset)
        return .result()
    }
}
