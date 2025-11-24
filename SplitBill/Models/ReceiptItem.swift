import Foundation
import SwiftData

@Model
final class ReceiptItem {
    var id: UUID
    var name: String
    var price: Double
    var assignedParticipants: [Participant]
    
    init(id: UUID = UUID(), name: String, price: Double, assignedParticipants: [Participant] = []) {
        self.id = id
        self.name = name
        self.price = price
        self.assignedParticipants = assignedParticipants
    }
}
