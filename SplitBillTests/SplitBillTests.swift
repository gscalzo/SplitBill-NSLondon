import XCTest
import SwiftData
@testable import SplitBill

final class EventViewModelTests: XCTestCase {
    var viewModel: EventViewModel!
    var event: Event!
    
    override func setUp() {
        super.setUp()
        event = Event(name: "Test Event")
        viewModel = EventViewModel(event: event, ocrService: MockOCRService())
    }
    
    func testAddParticipant() {
        viewModel.addParticipant(name: "Alice", colorHex: "#FF0000")
        XCTAssertEqual(event.participants.count, 1)
        XCTAssertEqual(event.participants.first?.name, "Alice")
    }
    
    func testScanReceipt() async {
        await viewModel.scanReceipt(image: UIImage())
        XCTAssertFalse(event.receiptItems.isEmpty)
        XCTAssertEqual(event.receiptItems.count, 9) // Mock returns 9 items
    }
    
    func testAssignItemEqualSplit() {
        let p1 = Participant(name: "Alice", colorHex: "#000")
        let p2 = Participant(name: "Bob", colorHex: "#FFF")
        event.participants = [p1, p2]
        
        let item = ReceiptItem(name: "Pizza", price: 20.0)
        event.receiptItems = [item]
        
        viewModel.assign(item: item, to: [p1, p2])
        
        XCTAssertEqual(viewModel.calculateTotal(for: p1), 10.0)
        XCTAssertEqual(viewModel.calculateTotal(for: p2), 10.0)
    }
    
    func testAssignItemSingle() {
        let p1 = Participant(name: "Alice", colorHex: "#000")
        let p2 = Participant(name: "Bob", colorHex: "#FFF")
        event.participants = [p1, p2]
        
        let item = ReceiptItem(name: "Beer", price: 5.0)
        event.receiptItems = [item]
        
        viewModel.assign(item: item, to: [p1])
        
        XCTAssertEqual(viewModel.calculateTotal(for: p1), 5.0)
        XCTAssertEqual(viewModel.calculateTotal(for: p2), 0.0)
    }
    
    func testUnassignedTotal() {
        let item = ReceiptItem(name: "Water", price: 2.0)
        event.receiptItems = [item]
        
        XCTAssertEqual(viewModel.calculateUnassignedTotal(), 2.0)
    }
    
    func testGrandTotal() {
        let item1 = ReceiptItem(name: "A", price: 10.0)
        let item2 = ReceiptItem(name: "B", price: 20.0)
        event.receiptItems = [item1, item2]
        
        XCTAssertEqual(viewModel.calculateGrandTotal(), 30.0)
    }
}
