import SwiftUI

struct ScanResultBottomPanel: View {
    let product: FoodProduct
    let onViewDetails: () -> Void
    let onScanAgain: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Divider()

            Button(action: onViewDetails) {
                HStack(spacing: 14) {
                    productThumbnail

                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 8) {
                            Image(systemName: statusIcon)
                                .font(.body.weight(.bold))
                            Text(statusTitle)
                                .font(.headline)
                        }
                        .foregroundStyle(statusColor)

                        Text(product.name)
                            .font(.subheadline)
                            .foregroundStyle(.primary)
                            .multilineTextAlignment(.leading)
                            .lineLimit(2)

                        if let brand = product.brand {
                            Text(brand)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }

                    Spacer(minLength: 8)

                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color(.tertiaryLabel))
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
            .buttonStyle(.plain)

            Button(action: onScanAgain) {
                Text("Scan another item")
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .buttonStyle(.plain)
            .foregroundStyle(Color.accentColor)
            .background(Color(.systemGray6))
        }
        .background(Color(.systemBackground))
    }

    @ViewBuilder
    private var productThumbnail: some View {
        if let imageURL = product.imageURL {
            AsyncImage(url: imageURL) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                default:
                    thumbnailPlaceholder
                }
            }
            .frame(width: 64, height: 64)
            .clipShape(RoundedRectangle(cornerRadius: 10))
        } else {
            thumbnailPlaceholder
        }
    }

    private var thumbnailPlaceholder: some View {
        RoundedRectangle(cornerRadius: 10)
            .fill(Color(.secondarySystemFill))
            .frame(width: 64, height: 64)
            .overlay {
                Image(systemName: "bag.fill")
                    .foregroundStyle(.secondary)
            }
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
        if product.analysis.hasContains {
            let names = product.analysis.contains.map(\.allergen.name).joined(separator: ", ")
            return "Contains \(names)"
        }
        if product.analysis.hasTraces {
            return "May contain traces"
        }
        return "Clear for your allergens"
    }
}

struct ScanLoadingBottomPanel: View {
    var body: some View {
        VStack(spacing: 0) {
            Divider()

            HStack(spacing: 14) {
                ProgressView()
                    .controlSize(.regular)

                Text("Checking ingredients…")
                    .font(.headline)
                    .foregroundStyle(.primary)

                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 20)
            .background(Color(.systemBackground))
        }
    }
}

#Preview {
    VStack {
        Spacer()
        ScanResultBottomPanel(
            product: FoodProduct(
                barcode: "0014100075233",
                name: "Goldfish Baked Snack Crackers Cheddar",
                brand: "Pepperidge Farm",
                ingredientsText: nil,
                imageURL: nil,
                analysis: AllergenAnalysis(
                    contains: [DetectedAllergen(allergen: AllergenDatabase.item(id: "wheat")!, source: .labeled)],
                    traces: []
                )
            ),
            onViewDetails: {},
            onScanAgain: {}
        )
    }
}
