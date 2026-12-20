import Foundation

struct KnownStrip: Codable, Identifiable, Hashable {
    let id: UUID
    var name: String
    var isEnabled = true
}
