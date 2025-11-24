import Foundation
import SwiftData

@Model
final class Event {
    var id: UUID
    var name: String
    var date: Date
    var participants: [Participant]
    var receiptItems: [ReceiptItem]
    
    init(id: UUID = UUID(), name: String, date: Date = Date(), participants: [Participant] = [], receiptItems: [ReceiptItem] = []) {
        self.id = id
        self.name = name
        self.date = date
        self.participants = participants
        self.receiptItems = receiptItems
    }
}
