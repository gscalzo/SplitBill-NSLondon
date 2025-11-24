import SwiftUI
import SwiftData

struct CreateEventView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var name = ""
    @State private var participants: [Participant] = []
    @State private var newParticipantName = ""
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Event Details")) {
                    TextField("Event Name", text: $name)
                }
                
                Section(header: Text("Participants")) {
                    ForEach(participants) { participant in
                        HStack {
                            Circle()
                                .fill(Color(hex: participant.colorHex))
                                .frame(width: 20, height: 20)
                            Text(participant.name)
                        }
                    }
                    .onDelete { indexSet in
                        participants.remove(atOffsets: indexSet)
                    }
                    
                    HStack {
                        TextField("New Participant", text: $newParticipantName)
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.words)
                            .textContentType(.name)
                        Button(action: addParticipant) {
                            Image(systemName: "plus.circle.fill")
                        }
                        .disabled(newParticipantName.isEmpty)
                    }
                }
            }
            .navigationTitle("New Event")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveEvent()
                        dismiss()
                    }
                    .disabled(name.isEmpty || participants.isEmpty)
                }
            }
        }
    }
    
    private func addParticipant() {
        let colors = ["#FF5733", "#33FF57", "#3357FF", "#F033FF", "#FF33A8", "#33FFF5"]
        let color = colors[participants.count % colors.count]
        let participant = Participant(name: newParticipantName, colorHex: color)
        participants.append(participant)
        newParticipantName = ""
    }
    
    private func saveEvent() {
        let event = Event(name: name, participants: participants)
        modelContext.insert(event)
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
