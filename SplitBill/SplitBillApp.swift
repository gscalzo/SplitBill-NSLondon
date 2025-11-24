//
//  SplitBillApp.swift
//  SplitBill
//
//  Created by giordano scalzo on 22/11/2025.
//

import SwiftUI
import SwiftData

@main
struct SplitBillApp: App {
    @State private var showSplash = true
    
    var sharedModelContainer: ModelContainer = {
        let isScreenshotMode = CommandLine.arguments.contains("-screenshotMode")
        
        let schema = Schema([
            Event.self,
            Participant.self,
            ReceiptItem.self
        ])
        
        // Use in-memory storage for screenshot mode to ensure a clean state
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: isScreenshotMode
        )

        do {
            let container = try ModelContainer(for: schema, configurations: [modelConfiguration])
            
            if isScreenshotMode {
                Task { @MainActor in
                    await createSampleData(in: container)
                }
            }
            
            return container
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            if showSplash && !CommandLine.arguments.contains("-screenshotMode") {
                SplashView(isPresented: $showSplash)
            } else {
                ContentView()
                    .modelContainer(sharedModelContainer)
            }
        }
    }
    
    @MainActor
    static func createSampleData(in container: ModelContainer) {
        let context = container.mainContext
        
        // Create Participants
        let alice = Participant(name: "Alice", colorHex: "#FF5733") // Red-ish
        let bob = Participant(name: "Bob", colorHex: "#3357FF")   // Blue-ish
        let charlie = Participant(name: "Charlie", colorHex: "#33FF57") // Green-ish
        
        context.insert(alice)
        context.insert(bob)
        context.insert(charlie)
        
        // Create Items
        let pizza = ReceiptItem(name: "Margherita Pizza", price: 12.00, assignedParticipants: [alice, bob])
        let cola = ReceiptItem(name: "Coca Cola", price: 3.50, assignedParticipants: [alice])
        let tiramisu = ReceiptItem(name: "Tiramisu", price: 6.00, assignedParticipants: []) // Unassigned
        let pasta = ReceiptItem(name: "Carbonara", price: 14.50, assignedParticipants: [charlie])
        let water = ReceiptItem(name: "Still Water", price: 2.50, assignedParticipants: [bob, charlie])
        
        // Create Event
        let event = Event(
            name: "Team Lunch",
            date: Date(),
            participants: [alice, bob, charlie],
            receiptItems: [pizza, cola, tiramisu, pasta, water]
        )
        
        context.insert(event)
        
        // Create other events for the list
        context.insert(Event(name: "Friday Night Drinks", date: Date().addingTimeInterval(-86400 * 2)))
        context.insert(Event(name: "Sunday Brunch", date: Date().addingTimeInterval(-86400 * 5)))
        
        try? context.save()
    }
}
