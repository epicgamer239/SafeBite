import SwiftUI

struct ContentView: View {
    @Environment(AllergenPreferencesStore.self) private var preferences
    @State private var viewModel = ScanViewModel()
    @State private var showAllergenSettings = false
    @State private var showOnboarding = false
    @State private var showBarcodeScanner = false

    private let quickActions: [QuickActionItem] = [
        QuickActionItem(
            id: "barcode",
            title: "Barcode Scanner",
            subtitle: "Scan food and check for allergens",
            icon: "barcode.viewfinder",
            color: .orange,
            isAvailable: true
        ),
        QuickActionItem(
            id: "photo",
            title: "Photo Label Scan",
            subtitle: "Coming soon",
            icon: "camera.viewfinder",
            color: .purple,
            isAvailable: false
        ),
        QuickActionItem(
            id: "history",
            title: "Scan History",
            subtitle: "Coming soon",
            icon: "clock.arrow.circlepath",
            color: .blue,
            isAvailable: false
        ),
        QuickActionItem(
            id: "safe-foods",
            title: "Safe Foods List",
            subtitle: "Coming soon",
            icon: "heart.text.square.fill",
            color: .green,
            isAvailable: false
        ),
        QuickActionItem(
            id: "insights",
            title: "Allergy Insights",
            subtitle: "Coming soon",
            icon: "chart.bar.fill",
            color: .pink,
            isAvailable: false
        )
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    headerSection

                    if !preferences.hasSelectedAllergens {
                        setupBanner
                    }

                    VStack(alignment: .leading, spacing: 14) {
                        Text("Quick Actions")
                            .font(.title.bold())

                        VStack(spacing: 12) {
                            ForEach(quickActions) { action in
                                QuickActionCard(item: action) {
                                    handleQuickAction(action)
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 32)
            }
            .background(Color(.systemGroupedBackground))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAllergenSettings = true
                    } label: {
                        Label("Allergens", systemImage: "list.bullet.clipboard")
                            .labelStyle(.iconOnly)
                            .overlay(alignment: .topTrailing) {
                                if preferences.hasSelectedAllergens {
                                    Text("\(preferences.selectedCount)")
                                        .font(.caption2.bold())
                                        .foregroundStyle(.white)
                                        .padding(.horizontal, 5)
                                        .padding(.vertical, 2)
                                        .background(Color.accentColor, in: Capsule())
                                        .offset(x: 8, y: -8)
                                }
                            }
                    }
                }
            }
            .navigationDestination(isPresented: $showBarcodeScanner) {
                BarcodeScannerScreen(viewModel: viewModel)
            }
            .onAppear {
                viewModel.configure(allergenPreferences: preferences)
            }
            .task {
                if !preferences.hasSelectedAllergens {
                    showOnboarding = true
                }
            }
            .sheet(isPresented: $showAllergenSettings) {
                NavigationStack {
                    AllergenSettingsView(isOnboarding: false)
                }
            }
            .sheet(isPresented: $showOnboarding) {
                NavigationStack {
                    AllergenSettingsView(isOnboarding: true)
                }
                .interactiveDismissDisabled()
            }
        }
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("SafeBite")
                .font(.largeTitle.bold())

            Text(headerSubtitle)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 8)
    }

    private var headerSubtitle: String {
        if preferences.hasSelectedAllergens {
            "Watching \(preferences.selectedCount) allergen\(preferences.selectedCount == 1 ? "" : "s")"
        } else {
            "Set up your allergen profile to get started"
        }
    }

    private var setupBanner: some View {
        Button {
            showAllergenSettings = true
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "exclamationmark.circle.fill")
                    .font(.title3)
                    .foregroundStyle(.orange)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Allergen profile needed")
                        .font(.subheadline.bold())
                        .foregroundStyle(.primary)
                    Text("Tap to choose what you're allergic to")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color(.tertiaryLabel))
            }
            .padding(16)
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
        }
        .buttonStyle(.plain)
    }

    private func handleQuickAction(_ action: QuickActionItem) {
        switch action.id {
        case "barcode":
            if preferences.hasSelectedAllergens {
                showBarcodeScanner = true
            } else {
                showAllergenSettings = true
            }
        default:
            break
        }
    }
}

#Preview {
    ContentView()
        .environment(AllergenPreferencesStore())
}
