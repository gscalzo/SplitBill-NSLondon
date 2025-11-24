import SwiftUI
import SwiftData

struct ItemAssignmentView: View {
    @Bindable var viewModel: EventViewModel
    @State private var selectedItem: ReceiptItem?
    
    var body: some View {
        List {
            ForEach(viewModel.event.receiptItems) { item in
                Button(action: { selectedItem = item }) {
                    HStack {
                        VStack(alignment: .leading) {
                            Text(item.name)
                                .font(.headline)
                            Text(String(format: "£%.2f", item.price))
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        if item.assignedParticipants.isEmpty {
                            Text("Unassigned")
                                .foregroundStyle(.red)
                                .font(.caption)
                        } else {
                            HStack(spacing: -5) {
                                ForEach(item.assignedParticipants) { participant in
                                    Circle()
                                        .fill(Color(hex: participant.colorHex))
                                        .frame(width: 20, height: 20)
                                        .overlay(Circle().stroke(Color.white, lineWidth: 1))
                                }
                            }
                        }
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .sheet(item: $selectedItem) { item in
            AssignmentSheet(item: item, participants: viewModel.event.participants) { participants in
                viewModel.assign(item: item, to: participants)
            }
            .presentationDetents([.medium])
        }
    }
}

struct AssignmentSheet: View {
    let item: ReceiptItem
    let participants: [Participant]
    let onAssign: ([Participant]) -> Void
    
    @Environment(\.dismiss) private var dismiss
    @State private var selectedParticipants: Set<Participant> = []
    
    var body: some View {
        NavigationStack {
            List {
                Section(header: Text("Assign \(item.name) - £\(String(format: "%.2f", item.price))")) {
                    Button("Split Equally (All)") {
                        selectedParticipants = Set(participants)
                    }
                    
                    ForEach(participants) { participant in
                        HStack {
                            Circle()
                                .fill(Color(hex: participant.colorHex))
                                .frame(width: 20, height: 20)
                            Text(participant.name)
                            Spacer()
                            if selectedParticipants.contains(participant) {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(.blue)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            if selectedParticipants.contains(participant) {
                                selectedParticipants.remove(participant)
                            } else {
                                selectedParticipants.insert(participant)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Assign Item")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        onAssign(Array(selectedParticipants))
                        dismiss()
                    }
                }
            }
            .onAppear {
                selectedParticipants = Set(item.assignedParticipants)
            }
        }
    }
}
