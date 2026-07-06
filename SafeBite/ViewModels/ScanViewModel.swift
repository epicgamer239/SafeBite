import Foundation

@MainActor
@Observable
final class ScanViewModel {
    enum Phase: Equatable {
        case scanning
        case loading
        case result(FoodProduct)
        case error(String)
    }

    var phase: Phase = .scanning

    private let service = OpenFoodFactsService()
    private var isProcessing = false
    private var allergenPreferences: AllergenPreferencesStore?

    func configure(allergenPreferences: AllergenPreferencesStore) {
        self.allergenPreferences = allergenPreferences
    }

    func handleScannedBarcode(_ barcode: String) {
        guard !isProcessing else { return }
        Task { await lookup(barcode: barcode) }
    }

    var needsAllergenSetup: Bool {
        allergenPreferences?.hasSelectedAllergens != true
    }

    func resetScanner() {
        isProcessing = false
        phase = .scanning
    }

    func dismissError() {
        isProcessing = false
        phase = .scanning
    }

    private func lookup(barcode: String) async {
        guard let allergenPreferences, allergenPreferences.hasSelectedAllergens else {
            phase = .error("Select your allergens before scanning. Tap the allergen icon in the toolbar.")
            return
        }

        isProcessing = true
        phase = .loading

        do {
            let product = try await service.fetchProduct(
                barcode: barcode,
                userAllergens: allergenPreferences.selectedItems
            )
            phase = .result(product)
        } catch {
            phase = .error(error.localizedDescription)
        }

        isProcessing = false
    }
}
