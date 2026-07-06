import SwiftUI

struct QuickActionItem: Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let isAvailable: Bool
}

struct QuickActionCard: View {
    let item: QuickActionItem
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: item.icon)
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 52, height: 52)
                    .background(item.color.opacity(item.isAvailable ? 1 : 0.45), in: RoundedRectangle(cornerRadius: 14))

                VStack(alignment: .leading, spacing: 4) {
                    Text(item.title)
                        .font(.headline)
                        .foregroundStyle(item.isAvailable ? .primary : .secondary)

                    Text(item.subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.leading)
                }

                Spacer(minLength: 8)

                if item.isAvailable {
                    Image(systemName: "chevron.right")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color(.tertiaryLabel))
                } else {
                    Text("Soon")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Color(.secondarySystemFill), in: Capsule())
                }
            }
            .padding(16)
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
        }
        .buttonStyle(.plain)
        .disabled(!item.isAvailable)
    }
}

#Preview {
    VStack(spacing: 12) {
        QuickActionCard(
            item: QuickActionItem(
                id: "barcode",
                title: "Barcode Scanner",
                subtitle: "Scan food and check for allergens",
                icon: "barcode.viewfinder",
                color: .orange,
                isAvailable: true
            ),
            action: {}
        )

        QuickActionCard(
            item: QuickActionItem(
                id: "history",
                title: "Scan History",
                subtitle: "Coming soon",
                icon: "clock.arrow.circlepath",
                color: .blue,
                isAvailable: false
            ),
            action: {}
        )
    }
    .padding()
    .background(Color(.systemGroupedBackground))
}
