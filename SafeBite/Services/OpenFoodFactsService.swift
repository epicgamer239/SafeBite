import Foundation

struct OpenFoodFactsService: Sendable {
    private let session: URLSession
    private let analyzer = AllergenAnalyzer()

    init(session: URLSession = .shared) {
        self.session = session
    }

    func fetchProduct(barcode: String, userAllergens: [AllergenItem]) async throws -> FoodProduct {
        let normalizedBarcode = barcode.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalizedBarcode.isEmpty else {
            throw ProductLookupError.notFound
        }

        var components = URLComponents(string: "https://world.openfoodfacts.org/api/v2/product/\(normalizedBarcode).json")!
        components.queryItems = [
            URLQueryItem(
                name: "fields",
                value: "product_name,brands,ingredients_text,allergens_tags,traces_tags,image_front_small_url"
            )
        ]

        guard let url = components.url else {
            throw ProductLookupError.invalidResponse
        }

        var request = URLRequest(url: url)
        request.setValue("SafeBite - iOS Allergy App", forHTTPHeaderField: "User-Agent")

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw ProductLookupError.networkError("Could not reach Open Food Facts. Check your connection.")
        }

        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw ProductLookupError.networkError("Food database returned an error.")
        }

        let decoded: OpenFoodFactsResponse
        do {
            decoded = try JSONDecoder().decode(OpenFoodFactsResponse.self, from: data)
        } catch {
            throw ProductLookupError.invalidResponse
        }

        guard decoded.status == 1, let offProduct = decoded.product else {
            throw ProductLookupError.notFound
        }

        let analysis = analyzer.analyze(
            allergensTags: offProduct.allergensTags,
            tracesTags: offProduct.tracesTags,
            ingredientsText: offProduct.ingredientsText,
            userAllergens: userAllergens
        )

        let name = offProduct.productName?.trimmingCharacters(in: .whitespacesAndNewlines)
        let brand = offProduct.brands?.trimmingCharacters(in: .whitespacesAndNewlines)

        return FoodProduct(
            barcode: normalizedBarcode,
            name: name?.isEmpty == false ? name! : "Unknown Product",
            brand: brand?.isEmpty == false ? brand : nil,
            ingredientsText: offProduct.ingredientsText,
            imageURL: offProduct.imageFrontSmallURL.flatMap(URL.init(string:)),
            analysis: analysis
        )
    }
}
