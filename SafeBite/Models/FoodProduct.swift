import Foundation

struct FoodProduct: Identifiable, Sendable, Equatable {
    let barcode: String
    let name: String
    let brand: String?
    let ingredientsText: String?
    let imageURL: URL?
    let analysis: AllergenAnalysis

    var id: String { barcode }
}

struct OpenFoodFactsResponse: Decodable, Sendable {
    let status: Int
    let product: OpenFoodFactsProduct?

    enum CodingKeys: String, CodingKey {
        case status
        case product
    }
}

struct OpenFoodFactsProduct: Decodable, Sendable {
    let productName: String?
    let brands: String?
    let ingredientsText: String?
    let allergensTags: [String]?
    let tracesTags: [String]?
    let imageFrontSmallURL: String?

    enum CodingKeys: String, CodingKey {
        case productName = "product_name"
        case brands
        case ingredientsText = "ingredients_text"
        case allergensTags = "allergens_tags"
        case tracesTags = "traces_tags"
        case imageFrontSmallURL = "image_front_small_url"
    }
}

enum ProductLookupError: LocalizedError, Sendable {
    case notFound
    case invalidResponse
    case networkError(String)

    var errorDescription: String? {
        switch self {
        case .notFound:
            "No product found for this barcode. Try another item or check the packaging."
        case .invalidResponse:
            "Received an unexpected response from the food database."
        case .networkError(let message):
            message
        }
    }
}
