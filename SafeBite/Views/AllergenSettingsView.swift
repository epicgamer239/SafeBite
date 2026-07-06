import SwiftUI

struct AllergenSettingsView: View {
    @Environment(AllergenPreferencesStore.self) private var preferences
    @Environment(\.dismiss) private var dismiss

    @State private var searchText = ""

    let isOnboarding: Bool

    private var searchResults: [AllergenItem] {
        AllergenDatabase.search(query: searchText, excluding: preferences.selectedIDs)
    }

    private var popularSuggestions: [AllergenItem] {
        AllergenDatabase.popular.filter { !preferences.isSelected($0) }
    }

    var body: some View {
        List {
            if isOnboarding {
                onboardingHeader
            }

            selectedSection

            if searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                popularSection
            } else {
                searchResultsSection
            }
        }
        .searchable(text: $searchText, prompt: "Search \(AllergenDatabase.count)+ allergens")
        .navigationTitle(isOnboarding ? "Your Allergens" : "Allergen Profile")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if isOnboarding {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Continue") { dismiss() }
                        .disabled(!preferences.hasSelectedAllergens)
                }
            } else {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private var onboardingHeader: some View {
        Section {
            VStack(alignment: .leading, spacing: 8) {
                Text("What are you allergic to?")
                    .font(.title2.bold())
                Text("Search our database of \(AllergenDatabase.count)+ allergens and add the ones that affect you. SafeBite will only flag those when you scan food.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding(.vertical, 4)
        }
    }

    @ViewBuilder
    private var selectedSection: some View {
        Section {
            if preferences.selectedItems.isEmpty {
                ContentUnavailableView(
                    "No allergens added",
                    systemImage: "magnifyingglass",
                    description: Text("Search above to find and add allergens to your profile.")
                )
                .listRowBackground(Color.clear)
            } else {
                ForEach(preferences.selectedItems) { item in
                    selectedRow(item)
                }
                .onDelete { offsets in
                    for index in offsets {
                        preferences.remove(preferences.selectedItems[index])
                    }
                }
            }
        } header: {
            HStack {
                Text("Your Profile")
                Spacer()
                if preferences.hasSelectedAllergens {
                    Text("\(preferences.selectedCount)")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    @ViewBuilder
    private var popularSection: some View {
        Section("Popular Allergens") {
            ForEach(popularSuggestions) { item in
                addableRow(item)
            }
        }
    }

    @ViewBuilder
    private var searchResultsSection: some View {
        Section("Search Results") {
            if searchResults.isEmpty {
                ContentUnavailableView.search(text: searchText)
                    .listRowBackground(Color.clear)
            } else {
                ForEach(searchResults) { item in
                    addableRow(item)
                }
            }
        }
    }

    private func selectedRow(_ item: AllergenItem) -> some View {
        HStack(spacing: 14) {
            allergenIcon(item, isSelected: true)

            VStack(alignment: .leading, spacing: 2) {
                Text(item.name)
                    .font(.body.weight(.medium))
                Text(item.category)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(Color.accentColor)
                .font(.title3)
        }
    }

    private func addableRow(_ item: AllergenItem) -> some View {
        Button {
            preferences.add(item)
            searchText = ""
        } label: {
            HStack(spacing: 14) {
                allergenIcon(item, isSelected: false)

                VStack(alignment: .leading, spacing: 2) {
                    Text(item.name)
                        .font(.body.weight(.medium))
                        .foregroundStyle(.primary)
                    Text(item.category)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Image(systemName: "plus.circle.fill")
                    .foregroundStyle(Color.accentColor)
                    .font(.title3)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func allergenIcon(_ item: AllergenItem, isSelected: Bool) -> some View {
        Image(systemName: item.iconName)
            .foregroundStyle(isSelected ? .white : .secondary)
            .frame(width: 34, height: 34)
            .background(
                isSelected ? Color.accentColor : Color(.secondarySystemFill),
                in: RoundedRectangle(cornerRadius: 8)
            )
    }
}

#Preview {
    NavigationStack {
        AllergenSettingsView(isOnboarding: true)
    }
    .environment(AllergenPreferencesStore())
}
