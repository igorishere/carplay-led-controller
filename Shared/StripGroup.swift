import Foundation

struct StripGroup: Codable, Identifiable, Hashable {
    let id: UUID
    var name: String
    var memberIDs: [UUID]
    var settings = StripSettings()
}
