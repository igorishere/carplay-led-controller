import WidgetKit

enum WidgetState {
    static let recentLimit = 3

    private static let recentColorsKey = "recentColors"
    private static let selectedTargetKey = "widgetTarget"

    static var recentColors: [RGB] {
        LedStorage.load(recentColorsKey) ?? []
    }

    static func recordRecent(_ color: RGB) {
        LedStorage.save(recentColors.pushingFront(color, limit: recentLimit), key: recentColorsKey)
        WidgetCenter.shared.reloadAllTimelines()
    }

    static var availableTargets: [NamedTarget] {
        let groups: [StripGroup] = LedStorage.load(LedStorage.groupsKey) ?? []
        let strips: [KnownStrip] = LedStorage.load(LedStorage.knownStripsKey) ?? []
        let groupTargets = groups.map { NamedTarget(target: .group($0.id), name: "\($0.name) (Grupo)") }
        let stripTargets = strips
            .filter(\.isEnabled)
            .map { NamedTarget(target: .strip($0.id), name: $0.name) }
        return groupTargets + stripTargets
    }

    static var selectedTarget: NamedTarget? {
        let targets = availableTargets
        let stored: LedTarget? = LedStorage.load(selectedTargetKey)
        return targets.first { $0.target == stored } ?? targets.first
    }

    static func selectTarget(offset: Int) {
        let targets = availableTargets
        guard !targets.isEmpty else { return }
        let current = targets.firstIndex { $0.target == selectedTarget?.target } ?? 0
        let next = (current + offset % targets.count + targets.count) % targets.count
        LedStorage.save(targets[next].target, key: selectedTargetKey)
        WidgetCenter.shared.reloadAllTimelines()
    }
}
