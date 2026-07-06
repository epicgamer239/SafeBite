import Foundation

@MainActor
@Observable
final class AllergenPreferencesStore {
    private let storageKey = "selectedAllergenIDs"
    private let legacyStorageKey = "selectedAllergens"

    private(set) var selectedIDs: Set<String> = [] {
        didSet { save() }
    }

    var hasSelectedAllergens: Bool { !selectedIDs.isEmpty }

    var selectedCount: Int { selectedIDs.count }

    var selectedItems: [AllergenItem] {
        AllergenDatabase.items(ids: selectedIDs)
    }

    init() {
        load()
    }

    func isSelected(_ item: AllergenItem) -> Bool {
        selectedIDs.contains(item.id)
    }

    func add(_ item: AllergenItem) {
        selectedIDs.insert(item.id)
    }

    func remove(_ item: AllergenItem) {
        selectedIDs.remove(item.id)
    }

    func remove(id: String) {
        selectedIDs.remove(id)
    }

    func clearAll() {
        selectedIDs = []
    }

    private func load() {
        if let ids = UserDefaults.standard.stringArray(forKey: storageKey) {
            selectedIDs = Set(ids)
            return
        }

        if let legacy = UserDefaults.standard.stringArray(forKey: legacyStorageKey) {
            selectedIDs = Set(legacy)
            save()
            UserDefaults.standard.removeObject(forKey: legacyStorageKey)
        }
    }

    private func save() {
        UserDefaults.standard.set(selectedIDs.sorted(), forKey: storageKey)
    }
}
