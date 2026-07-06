import Foundation

enum AllergenDetectionSource: String, Sendable, Equatable {
    case labeled = "Listed on label"
    case ingredients = "Found in ingredients"
    case traces = "May contain traces"
}

struct DetectedAllergen: Identifiable, Sendable, Equatable {
    let allergen: AllergenItem
    let source: AllergenDetectionSource

    var id: String { "\(allergen.id)-\(source.rawValue)" }
}

struct AllergenAnalysis: Sendable, Equatable {
    let contains: [DetectedAllergen]
    let traces: [DetectedAllergen]

    var hasContains: Bool { !contains.isEmpty }
    var hasTraces: Bool { !traces.isEmpty }
    var isClear: Bool { !hasContains && !hasTraces }
}

extension AllergenItem {
    var iconName: String {
        switch category {
        case "Dairy": "drop.fill"
        case "Eggs": "oval.fill"
        case "Tree Nuts": "leaf.fill"
        case "Legumes": "circle.grid.2x2.fill"
        case "Fish": "fish.fill"
        case "Shellfish", "Molluscs": "tortoise.fill"
        case "Gluten & Grains": "wheat"
        case "Seeds": "circle.dotted"
        case "Fruits": "apple.logo"
        case "Vegetables": "carrot.fill"
        case "Spices & Herbs": "flame.fill"
        case "Additives": "exclamationmark.triangle.fill"
        case "Meat": "fork.knife"
        case "Sweeteners": "cube.fill"
        case "Baked Goods": "birthday.cake.fill"
        case "Oils & Fats": "drop.circle.fill"
        case "Beverages": "cup.and.saucer.fill"
        case "Mushrooms": "cloud.fill"
        case "Prepared Foods": "takeoutbag.and.cup.and.straw.fill"
        default: "circle.hexagongrid.fill"
        }
    }
}
