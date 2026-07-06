import SwiftUI

struct ProductResultView: View {
    let product: FoodProduct
    let trackedAllergenCount: Int
    let onScanAgain: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                headerSection
                statusBanner
                allergenSections
                ingredientsSection
                scanAgainButton
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
    }

    private var headerSection: some View {
        HStack(alignment: .top, spacing: 16) {
            productImage

            VStack(alignment: .leading, spacing: 6) {
                Text(product.name)
                    .font(.title2.bold())
                    .fixedSize(horizontal: false, vertical: true)

                if let brand = product.brand {
                    Text(brand)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Text("Barcode: \(product.barcode)")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private var productImage: some View {
        if let imageURL = product.imageURL {
            AsyncImage(url: imageURL) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                default:
                    imagePlaceholder
                }
            }
            .frame(width: 88, height: 88)
            .clipShape(RoundedRectangle(cornerRadius: 12))
        } else {
            imagePlaceholder
        }
    }

    private var imagePlaceholder: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(Color(.secondarySystemFill))
            .frame(width: 88, height: 88)
            .overlay {
                Image(systemName: "bag.fill")
                    .font(.title2)
                    .foregroundStyle(.secondary)
            }
    }

    private var statusBanner: some View {
        HStack(spacing: 12) {
            Image(systemName: statusIcon)
                .font(.title2)
            VStack(alignment: .leading, spacing: 4) {
                Text(statusTitle)
                    .font(.headline)
                Text(statusSubtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding()
        .background(statusColor.opacity(0.15), in: RoundedRectangle(cornerRadius: 16))
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .stroke(statusColor.opacity(0.35), lineWidth: 1)
        }
    }

    @ViewBuilder
    private var allergenSections: some View {
        if product.analysis.hasContains {
            allergenGroup(
                title: "Contains Your Allergens",
                subtitle: "This product lists allergens from your profile",
                items: product.analysis.contains,
                color: .red
            )
        }

        if product.analysis.hasTraces {
            allergenGroup(
                title: "May Contain Traces",
                subtitle: "Cross-contamination risk for allergens in your profile",
                items: product.analysis.traces,
                color: .orange
            )
        }

        if product.analysis.isClear {
            VStack(alignment: .leading, spacing: 8) {
                Label("Clear For Your Allergens", systemImage: "checkmark.shield.fill")
                    .font(.headline)
                    .foregroundStyle(.green)
                Text("We didn't find any of your \(trackedAllergenCount) tracked allergen\(trackedAllergenCount == 1 ? "" : "s") in the label or ingredients. Always double-check the physical packaging.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.green.opacity(0.1), in: RoundedRectangle(cornerRadius: 16))
        }
    }

    private func allergenGroup(
        title: String,
        subtitle: String,
        items: [DetectedAllergen],
        color: Color
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            ForEach(items) { item in
                HStack(spacing: 12) {
                    Image(systemName: item.allergen.iconName)
                        .foregroundStyle(color)
                        .frame(width: 24)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.allergen.name)
                            .font(.body.weight(.semibold))
                        Text(item.source.rawValue)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                }
                .padding(.vertical, 4)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(color.opacity(0.08), in: RoundedRectangle(cornerRadius: 16))
    }

    @ViewBuilder
    private var ingredientsSection: some View {
        if let ingredients = product.ingredientsText, !ingredients.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                Text("Ingredients")
                    .font(.headline)
                Text(ingredients)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
        }
    }

    private var scanAgainButton: some View {
        Button(action: onScanAgain) {
            Label("Scan Another Product", systemImage: "barcode.viewfinder")
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .controlSize(.large)
        .padding(.top, 8)
    }

    private var statusColor: Color {
        if product.analysis.hasContains { .red }
        else if product.analysis.hasTraces { .orange }
        else { .green }
    }

    private var statusIcon: String {
        if product.analysis.hasContains { "exclamationmark.triangle.fill" }
        else if product.analysis.hasTraces { "exclamationmark.circle.fill" }
        else { "checkmark.circle.fill" }
    }

    private var statusTitle: String {
        if product.analysis.hasContains { "Your Allergens Found" }
        else if product.analysis.hasTraces { "Trace Warning" }
        else { "Looks Clear For You" }
    }

    private var statusSubtitle: String {
        let containsCount = product.analysis.contains.count
        let tracesCount = product.analysis.traces.count

        if product.analysis.hasContains && product.analysis.hasTraces {
            return "\(containsCount) of your allergen\(containsCount == 1 ? "" : "s") found, plus \(tracesCount) trace warning\(tracesCount == 1 ? "" : "s")"
        }
        if product.analysis.hasContains {
            return "\(containsCount) allergen\(containsCount == 1 ? "" : "s") from your profile detected"
        }
        if product.analysis.hasTraces {
            return "\(tracesCount) possible trace allergen\(tracesCount == 1 ? "" : "s") from your profile"
        }
        return "None of your \(trackedAllergenCount) tracked allergen\(trackedAllergenCount == 1 ? "" : "s") were found"
    }
}

#Preview {
    ProductResultView(
        product: FoodProduct(
            barcode: "0014100075233",
            name: "Goldfish Baked Snack Crackers Cheddar",
            brand: "Pepperidge Farm",
            ingredientsText: "Made with smiles and enriched wheat flour, cheddar cheese, salt, enzymes...",
            imageURL: nil,
            analysis: AllergenAnalysis(
                contains: [
                    DetectedAllergen(allergen: AllergenDatabase.item(id: "wheat")!, source: .labeled),
                    DetectedAllergen(allergen: AllergenDatabase.item(id: "milk")!, source: .labeled),
                    DetectedAllergen(allergen: AllergenDatabase.item(id: "soy")!, source: .labeled)
                ],
                traces: []
            )
        ),
        trackedAllergenCount: 3,
        onScanAgain: {}
    )
}
