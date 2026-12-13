import AppIntents
import os

enum LedAction: String, AppEnum {
    case red, green, blue, on, off

    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Ação da fita"
    static let caseDisplayRepresentations: [LedAction: DisplayRepresentation] = [
        .red: "Vermelho", .green: "Verde", .blue: "Azul", .on: "Ligar", .off: "Desligar",
    ]

    var command: LedCommand {
        switch self {
        case .red: .color(255, 0, 0)
        case .green: .color(0, 255, 0)
        case .blue: .color(0, 0, 255)
        case .on: .on
        case .off: .off
        }
    }
}

enum LedIntentMode {
    static let runInWidgetProcess = false
}

struct LedWidgetActionIntent: AppIntent {
    static let title: LocalizedStringResource = "Controlar fitas de LED (widget)"
    static let isDiscoverable = false

    @Parameter(title: "Ação") var action: LedAction

    init() {}
    init(action: LedAction) { self.action = action }

    @MainActor
    func perform() async throws -> some IntentResult {
        ledLog.notice("[\(processTag, privacy: .public)] widget-intent INÍCIO: \(action.rawValue, privacy: .public)")
        let ok = await LedManager.shared.sendAndWait(action.command)
        ledLog.notice("[\(processTag, privacy: .public)] widget-intent FIM: ok=\(ok)")
        return .result()
    }
}

struct LedActionIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Controlar fitas de LED"

    @Parameter(title: "Ação") var action: LedAction

    init() {}
    init(action: LedAction) { self.action = action }

    @MainActor
    func perform() async throws -> some IntentResult {
        ledLog.notice("[\(processTag, privacy: .public)] intent INÍCIO: \(action.rawValue, privacy: .public)")
        let ok = await LedManager.shared.sendAndWait(action.command)
        ledLog.notice("[\(processTag, privacy: .public)] intent FIM: ok=\(ok)")
        return .result()
    }
}
