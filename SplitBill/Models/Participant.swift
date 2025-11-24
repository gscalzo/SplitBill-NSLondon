import Foundation
import SwiftData

@Model
final class Participant {
    var id: UUID
    var name: String
    var colorHex: String
    
    init(id: UUID = UUID(), name: String, colorHex: String) {
        self.id = id
        self.name = name
        self.colorHex = colorHex
    }
}
