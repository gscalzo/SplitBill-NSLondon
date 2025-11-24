import Foundation
import UIKit

protocol OCRServiceProtocol {
    func scanReceipt(image: UIImage) async throws -> [ReceiptItem]
}

class MockOCRService: OCRServiceProtocol {
    func scanReceipt(image: UIImage) async throws -> [ReceiptItem] {
        // Simulate network/processing delay
        try await Task.sleep(nanoseconds: 1 * 1_000_000_000)
        
        return [
            ReceiptItem(name: "Appetizer Platter", price: 18.50),
            ReceiptItem(name: "Grilled Salmon", price: 24.00),
            ReceiptItem(name: "Steak Frites", price: 28.00),
            ReceiptItem(name: "Vegetarian Pasta", price: 16.00),
            ReceiptItem(name: "Bottle of Red Wine", price: 45.00),
            ReceiptItem(name: "Sparkling Water", price: 6.00),
            ReceiptItem(name: "Chocolate Cake", price: 9.00),
            ReceiptItem(name: "Espresso", price: 3.50),
            ReceiptItem(name: "Espresso", price: 3.50)
        ]
    }
}
