import Foundation

enum LedTarget: Codable, Hashable {
    case strip(UUID)
    case group(UUID)
}

extension LedTarget {
    init?(rawValue: String) {
        let parts = rawValue.split(separator: ":", maxSplits: 1).map(String.init)
        guard parts.count == 2, let id = UUID(uuidString: parts[1]) else { return nil }
        switch parts[0] {
        case "strip": self = .strip(id)
        case "group": self = .group(id)
        default: return nil
        }
    }

    var rawValue: String {
        switch self {
        case let .strip(id): "strip:\(id.uuidString)"
        case let .group(id): "group:\(id.uuidString)"
        }
    }
}
