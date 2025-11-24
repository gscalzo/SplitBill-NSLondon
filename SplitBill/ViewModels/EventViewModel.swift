import Foundation
import SwiftUI
import SwiftData

@Observable
class EventViewModel {
    var event: Event
    var isScanning: Bool = false
    var errorMessage: String?
    
    private let ocrService: OCRServiceProtocol
    
    init(event: Event, ocrService: OCRServiceProtocol = OpenAIOCRService()) {
        self.event = event
        self.ocrService = ocrService	
    }
    
    func addParticipant(name: String, colorHex: String) {
        let participant = Participant(name: name, colorHex: colorHex)
        event.participants.append(participant)
    }
    
    func scanReceipt(image: UIImage) async {
        isScanning = true
        errorMessage = nil
        
        do {
            let items = try await ocrService.scanReceipt(image: image)
            await MainActor.run {
                event.receiptItems.append(contentsOf: items)
                isScanning = false
            }
        } catch {
            await MainActor.run {
                errorMessage = "Failed to scan receipt: \(error.localizedDescription)"
                isScanning = false
            }
        }
    }
    
    func assign(item: ReceiptItem, to participants: [Participant]) {
        item.assignedParticipants = participants
    }
    
    func calculateTotal(for participant: Participant) -> Double {
        var total: Double = 0
        
        for item in event.receiptItems {
            if item.assignedParticipants.contains(where: { $0.id == participant.id }) {
                total += item.price / Double(item.assignedParticipants.count)
            }
        }
        
        return total
    }
    
    func calculateUnassignedTotal() -> Double {
        var total: Double = 0
        for item in event.receiptItems {
            if item.assignedParticipants.isEmpty {
                total += item.price
            }
        }
        return total
    }
    
    func calculateGrandTotal() -> Double {
        event.receiptItems.reduce(0) { $0 + $1.price }
    }
}
