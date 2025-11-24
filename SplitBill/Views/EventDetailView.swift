import SwiftUI
import SwiftData

struct EventDetailView: View {
    @State private var viewModel: EventViewModel
    @State private var selectedTab = 0
    
    init(event: Event) {
        _viewModel = State(initialValue: EventViewModel(event: event))
    }
    
    var body: some View {
        TabView(selection: $selectedTab) {
            VStack {
                if viewModel.event.receiptItems.isEmpty {
                    ContentUnavailableView("No Items", systemImage: "receipt", description: Text("Scan a receipt to get started"))
                    
                    ScannerView { image in
                        Task {
                            await viewModel.scanReceipt(image: image)
                        }
                    }
                } else {
                    ItemAssignmentView(viewModel: viewModel)
                        .overlay(alignment: .bottomTrailing) {
                            // Floating action button for scanning more?
                            // Or just put it in toolbar
                        }
                }
            }
            .tabItem {
                Label("Items", systemImage: "list.bullet")
            }
            .tag(0)
            
            BreakdownView(viewModel: viewModel)
                .tabItem {
                    Label("Breakdown", systemImage: "chart.pie")
                }
                .tag(1)
        }
        .navigationTitle(viewModel.event.name)
        .toolbar {
            if selectedTab == 0 && !viewModel.event.receiptItems.isEmpty {
                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink(destination: ScannerView { image in
                        Task {
                            await viewModel.scanReceipt(image: image)
                        }
                    }) {
                        Image(systemName: "camera")
                    }
                }
            }
        }
        .overlay {
            if viewModel.isScanning {
                ZStack {
                    Color.black.opacity(0.4)
                        .ignoresSafeArea()
                    ProgressView("Scanning Receipt...")
                        .padding()
                        .background(Color(uiColor: .systemBackground))
                        .cornerRadius(10)
                }
            }
        }
        .alert("Error", isPresented: Binding(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }
}
