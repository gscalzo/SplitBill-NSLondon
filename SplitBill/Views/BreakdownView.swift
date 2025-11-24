import SwiftUI

struct BreakdownView: View {
    var viewModel: EventViewModel
    
    var body: some View {
        List {
            Section(header: Text("Summary")) {
                HStack {
                    Text("Grand Total")
                    Spacer()
                    Text(String(format: "£%.2f", viewModel.calculateGrandTotal()))
                        .bold()
                }
                
                HStack {
                    Text("Unassigned")
                    Spacer()
                    Text(String(format: "£%.2f", viewModel.calculateUnassignedTotal()))
                        .foregroundStyle(.red)
                }
            }
            
            Section(header: Text("Per Participant")) {
                ForEach(viewModel.event.participants) { participant in
                    HStack {
                        Circle()
                            .fill(Color(hex: participant.colorHex))
                            .frame(width: 20, height: 20)
                        Text(participant.name)
                        Spacer()
                        Text(String(format: "£%.2f", viewModel.calculateTotal(for: participant)))
                    }
                }
            }
        }
    }
}
