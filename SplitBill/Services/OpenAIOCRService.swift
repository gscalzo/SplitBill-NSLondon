import Foundation
import UIKit

class OpenAIOCRService: OCRServiceProtocol {
    private let apiKey = REPLACE_WITH_YOUR_API_KEY
    private let endpoint = "https://api.openai.com/v1/chat/completions"
    
    func scanReceipt(image: UIImage) async throws -> [ReceiptItem] {
        let resizedImage = resizeImage(image: image, targetSize: CGSize(width: 1024, height: 1024))
        guard let base64Image = resizedImage.jpegData(compressionQuality: 0.5)?.base64EncodedString() else {
            throw NSError(domain: "OpenAIOCRService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Failed to encode image"])
        }
        
        let prompt = """
        Analyze this image to determine if it's a UK expense receipt. 
        
        PARSING METHODOLOGY:
        1. First, identify the location of the items section on the receipt
        2. Locate the items listed vertically on the left side of the receipt
        3. Find the corresponding prices for each item on the right side
        4. Match each item to its price by going through them in order from top to bottom
        5. Look for quantity indicators before item names (e.g., "2x", "3 ", "2 ×")
        
        You must always return a JSON object with ALL four fields: error, items, service, total
        
        If it is NOT a valid receipt or the image is unclear:
        {"error": "description of why it's not a valid receipt", "items": null, "service": null, "total": null}
        
        If it IS a valid UK receipt:
        {"error": null, "items": [{"name": "Pizza", "quantity": 2, "cost": 20.00}, {"name": "Espresso", "quantity": 3, "cost": 9.00}], "service": 2.90, "total": 31.90}
        
        ITEM PARSING RULES:
        - Scan the receipt from top to bottom
        - Items are typically listed on the left, prices on the right
        - Look for quantity indicators: "2x Pizza", "3 Espresso", "2 × Item"
        - If no quantity is specified, default to 1
        - The cost should be the TOTAL cost for that quantity
        - Ignore section headers like "FOOD", "DRINKS", etc.
        - Skip non-item lines like date, payment method, etc.
        
        EXAMPLES:
        Receipt line: "2 Margherita Pizza        £20.00"
        → {"name": "Margherita Pizza", "quantity": 2, "cost": 20.00}
        
        Receipt line: "Espresso                  £3.00"
        → {"name": "Espresso", "quantity": 1, "cost": 3.00}
        
        Receipt line: "3x Americano              £9.00"
        → {"name": "Americano", "quantity": 3, "cost": 9.00}
        
        GENERAL RULES:
        - Always include all four fields (error, items, service, total)
        - Use null for fields that don't apply
        - Use British pound values as numbers (e.g., 12.50 not "£12.50")
        - Service charge may be labeled as "Service", "Service Charge", "Tip", etc.
        - Total is usually at the bottom and may be labeled "Total", "Amount Due", etc.
        """
        
        let requestBody: [String: Any] = [
            "model": "gpt-5.1",
            "messages": [
                [
                    "role": "user",
                    "content": [
                        [
                            "type": "text",
                            "text": prompt
                        ],
                        [
                            "type": "image_url",
                            "image_url": [
                                "url": "data:image/jpeg;base64,\(base64Image)"
                            ]
                        ]
                    ]
                ]
            ],
            "max_completion_tokens": 1000,
            "response_format": ["type": "json_object"]
        ]
        
        guard let url = URL(string: endpoint) else {
            throw NSError(domain: "OpenAIOCRService", code: -2, userInfo: [NSLocalizedDescriptionKey: "Invalid URL"])
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = 60
        
        // Trim whitespace and newlines from the API key to prevent header issues
        let cleanApiKey = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        request.addValue("Bearer \(cleanApiKey)", forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        if let jsonString = String(data: data, encoding: .utf8) {
            print("🔴 Raw OpenAI Response: \(jsonString)")
        }
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            let errorMsg = String(data: data, encoding: .utf8) ?? "Unknown error"
            print("🔴 API Error: \(errorMsg)")
            throw NSError(domain: "OpenAIOCRService", code: -3, userInfo: [NSLocalizedDescriptionKey: "API Request failed: \(errorMsg)"])
        }
        
        let openAIResponse = try JSONDecoder().decode(OpenAIResponse.self, from: data)
        
        guard let content = openAIResponse.choices.first?.message.content,
              let data = content.data(using: .utf8) else {
            print("🔴 Invalid response format or missing content")
            throw NSError(domain: "OpenAIOCRService", code: -4, userInfo: [NSLocalizedDescriptionKey: "Invalid response format"])
        }
        
        print("🔴 Content to parse: \(content)")
        
        let receiptResponse = try JSONDecoder().decode(ReceiptResponse.self, from: data)
        
        if let error = receiptResponse.error {
            throw NSError(domain: "OpenAIOCRService", code: -5, userInfo: [NSLocalizedDescriptionKey: error])
        }
        
        var receiptItems: [ReceiptItem] = []
        
        if let items = receiptResponse.items {
            for item in items {
                let quantity = item.quantity
                let unitPrice = item.cost / Double(quantity)
                
                for _ in 0..<quantity {
                    receiptItems.append(ReceiptItem(name: item.name, price: unitPrice))
                }
            }
        }
        
        if let service = receiptResponse.service, service > 0 {
            receiptItems.append(ReceiptItem(name: "Service Charge", price: service))
        }
        
        return receiptItems
    }
    private func resizeImage(image: UIImage, targetSize: CGSize) -> UIImage {
        let size = image.size
        
        let widthRatio  = targetSize.width  / size.width
        let heightRatio = targetSize.height / size.height
        
        // Figure out what our orientation is, and use that to form the rectangle
        var newSize: CGSize
        if(widthRatio > heightRatio) {
            newSize = CGSize(width: size.width * heightRatio, height: size.height * heightRatio)
        } else {
            newSize = CGSize(width: size.width * widthRatio,  height: size.height * widthRatio)
        }
        
        // This is the rect that we've calculated out and this is what is actually used below
        let rect = CGRect(x: 0, y: 0, width: newSize.width, height: newSize.height)
        
        // Actually do the resizing to the rect using the ImageContext stuff
        UIGraphicsBeginImageContextWithOptions(newSize, false, 1.0)
        image.draw(in: rect)
        let newImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        
        return newImage ?? image
    }
}

// MARK: - Response Models

private struct OpenAIResponse: Codable {
    struct Choice: Codable {
        struct Message: Codable {
            let content: String
        }
        let message: Message
    }
    let choices: [Choice]
}

private struct ReceiptResponse: Codable {
    struct Item: Codable {
        let name: String
        let quantity: Int
        let cost: Double
    }
    let error: String?
    let items: [Item]?
    let service: Double?
    let total: Double?
}
