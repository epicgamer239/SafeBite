import Foundation

struct AllergenAnalyzer: Sendable {
    func analyze(
        allergensTags: [String]?,
        tracesTags: [String]?,
        ingredientsText: String?,
        userAllergens: [AllergenItem]
    ) -> AllergenAnalysis {
        let labeledTags = Set((allergensTags ?? []).map { $0.lowercased() })
        let traceTags = Set((tracesTags ?? []).map { $0.lowercased() })
        let ingredients = ingredientsText?.lowercased() ?? ""

        var contains: [DetectedAllergen] = []
        var traces: [DetectedAllergen] = []

        for allergen in userAllergens {
            let tags = allergen.offTags.map { $0.lowercased() }

            if tags.contains(where: { labeledTags.contains($0) }) {
                contains.append(DetectedAllergen(allergen: allergen, source: .labeled))
                continue
            }

            if tags.contains(where: { traceTags.contains($0) }) {
                traces.append(DetectedAllergen(allergen: allergen, source: .traces))
                continue
            }

            if !ingredients.isEmpty,
               allergen.keywords.contains(where: { keyword in
                   containsWholeWord(keyword, in: ingredients)
               }) {
                contains.append(DetectedAllergen(allergen: allergen, source: .ingredients))
            }
        }

        return AllergenAnalysis(contains: contains, traces: traces)
    }

    private func containsWholeWord(_ word: String, in text: String) -> Bool {
        let pattern = "\\b\(NSRegularExpression.escapedPattern(for: word))\\b"
        guard let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive) else {
            return text.contains(word)
        }
        let range = NSRange(text.startIndex..., in: text)
        return regex.firstMatch(in: text, options: [], range: range) != nil
    }
}
