import SwiftUI

struct BarcodeScannerScreen: View {
    @Environment(AllergenPreferencesStore.self) private var preferences
    @Bindable var viewModel: ScanViewModel
    @State private var isScanningEnabled = true
    @State private var detailProduct: FoodProduct?

    var body: some View {
        ZStack(alignment: .bottom) {
            scannerContent

            ScannerViewfinderOverlay(isScanning: isScanningEnabled && !isLoading)
                .ignoresSafeArea()

            bottomPanel
                .animation(.spring(response: 0.35, dampingFraction: 0.86), value: viewModel.phase)
        }
        .background(Color.black)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .alert("Lookup Failed", isPresented: errorBinding) {
            Button("Try Again") {
                viewModel.dismissError()
                isScanningEnabled = true
            }
        } message: {
            if case .error(let message) = viewModel.phase {
                Text(message)
            }
        }
        .sheet(item: $detailProduct) { product in
            NavigationStack {
                ProductResultView(
                    product: product,
                    trackedAllergenCount: preferences.selectedCount
                ) {
                    detailProduct = nil
                    resumeScanning()
                }
                .navigationTitle("Results")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Done") {
                            detailProduct = nil
                            resumeScanning()
                        }
                    }
                }
            }
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
        }
        .onAppear {
            viewModel.resetScanner()
            isScanningEnabled = true
        }
        .onChange(of: viewModel.phase) { _, newPhase in
            switch newPhase {
            case .scanning:
                isScanningEnabled = true
            case .loading:
                isScanningEnabled = false
            case .result:
                isScanningEnabled = false
            case .error:
                isScanningEnabled = false
            }
        }
    }

    @ViewBuilder
    private var scannerContent: some View {
        #if os(iOS)
        BarcodeScannerView(isScanningEnabled: $isScanningEnabled) { barcode in
            viewModel.handleScannedBarcode(barcode)
        }
        .ignoresSafeArea()
        #else
        unavailablePlaceholder
        #endif
    }

    @ViewBuilder
    private var bottomPanel: some View {
        switch viewModel.phase {
        case .loading:
            ScanLoadingBottomPanel()
                .transition(.move(edge: .bottom).combined(with: .opacity))

        case .result(let product):
            ScanResultBottomPanel(
                product: product,
                onViewDetails: { detailProduct = product },
                onScanAgain: resumeScanning
            )
            .transition(.move(edge: .bottom).combined(with: .opacity))

        default:
            EmptyView()
        }
    }

    #if !os(iOS)
    private var unavailablePlaceholder: some View {
        VStack(spacing: 16) {
            Image(systemName: "barcode.viewfinder")
                .font(.system(size: 64))
                .foregroundStyle(.secondary)
            Text("Barcode scanning is available on iPhone.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGroupedBackground))
    }
    #endif

    private var isLoading: Bool {
        if case .loading = viewModel.phase { return true }
        return false
    }

    private func resumeScanning() {
        detailProduct = nil
        viewModel.resetScanner()
        isScanningEnabled = true
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: {
                if case .error = viewModel.phase { return true }
                return false
            },
            set: { isPresented in
                if !isPresented {
                    viewModel.dismissError()
                    isScanningEnabled = true
                }
            }
        )
    }
}
