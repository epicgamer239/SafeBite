import Foundation

struct AllergenItem: Identifiable, Hashable, Sendable, Codable, Equatable {
    let id: String
    let name: String
    let category: String
    let keywords: [String]
    let offTags: [String]
}

enum AllergenDatabase {
    static let all: [AllergenItem] = buildDatabase()

    private static let byID: [String: AllergenItem] = {
        Dictionary(uniqueKeysWithValues: all.map { ($0.id, $0) })
    }()

    static var count: Int { all.count }

    static func item(id: String) -> AllergenItem? {
        byID[id]
    }

    static func items(ids: Set<String>) -> [AllergenItem] {
        ids.compactMap { byID[$0] }.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    static func search(query: String, excluding selectedIDs: Set<String> = []) -> [AllergenItem] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }

        let needle = trimmed.lowercased()
        return all.filter { item in
            guard !selectedIDs.contains(item.id) else { return false }
            if item.name.lowercased().contains(needle) { return true }
            if item.category.lowercased().contains(needle) { return true }
            return item.keywords.contains { $0.lowercased().contains(needle) }
        }
        .sorted { lhs, rhs in
            let lhsStarts = lhs.name.lowercased().hasPrefix(needle)
            let rhsStarts = rhs.name.lowercased().hasPrefix(needle)
            if lhsStarts != rhsStarts { return lhsStarts }
            return lhs.name.localizedCaseInsensitiveCompare(rhs.name) == .orderedAscending
        }
    }

    static let popularIDs: [String] = [
        "milk", "eggs", "peanuts", "tree-nuts", "almond", "walnut", "cashew",
        "wheat", "gluten", "soy", "fish", "shellfish", "shrimp", "sesame",
        "mustard", "celery", "lupin", "sulphites", "corn", "coconut", "garlic", "onion"
    ]

    static var popular: [AllergenItem] {
        popularIDs.compactMap { byID[$0] }
    }

    // MARK: - Database

    private static func buildDatabase() -> [AllergenItem] {
        var items: [AllergenItem] = []
        items.append(contentsOf: dairy)
        items.append(contentsOf: eggs)
        items.append(contentsOf: treeNuts)
        items.append(contentsOf: peanutsAndLegumes)
        items.append(contentsOf: fish)
        items.append(contentsOf: shellfish)
        items.append(contentsOf: molluscs)
        items.append(contentsOf: glutenAndGrains)
        items.append(contentsOf: seeds)
        items.append(contentsOf: fruits)
        items.append(contentsOf: vegetables)
        items.append(contentsOf: spicesAndHerbs)
        items.append(contentsOf: additives)
        items.append(contentsOf: meats)
        items.append(contentsOf: sweeteners)
        items.append(contentsOf: other)
        items.append(contentsOf: bakedGoods)
        items.append(contentsOf: oilsAndFats)
        items.append(contentsOf: beverages)
        items.append(contentsOf: mushrooms)
        items.append(contentsOf: internationalFoods)
        assert(Set(items.map(\.id)).count == items.count, "Duplicate allergen IDs in database")
        return items
    }

    private static func make(
        _ id: String,
        _ name: String,
        category: String,
        keywords: [String]? = nil,
        offTags: [String] = []
    ) -> AllergenItem {
        let normalizedKeywords = keywords ?? [name.lowercased(), id.replacingOccurrences(of: "-", with: " ")]
        return AllergenItem(
            id: id,
            name: name,
            category: category,
            keywords: Array(Set(normalizedKeywords)),
            offTags: offTags
        )
    }

    // MARK: - Categories

    private static let dairy: [AllergenItem] = [
        make("milk", "Milk", category: "Dairy", keywords: ["milk", "dairy", "lactose"], offTags: ["en:milk"]),
        make("whey", "Whey", category: "Dairy", keywords: ["whey", "whey protein"], offTags: ["en:milk"]),
        make("casein", "Casein", category: "Dairy", keywords: ["casein", "caseinate"], offTags: ["en:milk"]),
        make("lactose", "Lactose", category: "Dairy", keywords: ["lactose"], offTags: ["en:milk"]),
        make("butter", "Butter", category: "Dairy", keywords: ["butter", "ghee"], offTags: ["en:milk"]),
        make("cheese", "Cheese", category: "Dairy", keywords: ["cheese", "cheddar", "mozzarella", "parmesan"], offTags: ["en:milk"]),
        make("cream", "Cream", category: "Dairy", keywords: ["cream", "half-and-half", "heavy cream"], offTags: ["en:milk"]),
        make("yogurt", "Yogurt", category: "Dairy", keywords: ["yogurt", "yoghurt"], offTags: ["en:milk"]),
        make("buttermilk", "Buttermilk", category: "Dairy", offTags: ["en:milk"]),
        make("custard", "Custard", category: "Dairy", offTags: ["en:milk"]),
        make("lactalbumin", "Lactalbumin", category: "Dairy", offTags: ["en:milk"]),
        make("lactoglobulin", "Lactoglobulin", category: "Dairy", offTags: ["en:milk"]),
        make("recaldent", "Recaldent", category: "Dairy", keywords: ["recaldent"], offTags: ["en:milk"]),
        make("nougat", "Nougat", category: "Dairy", keywords: ["nougat"], offTags: ["en:milk"]),
        make("goat-milk", "Goat Milk", category: "Dairy", keywords: ["goat milk", "goat cheese"], offTags: ["en:milk"]),
        make("sheep-milk", "Sheep Milk", category: "Dairy", keywords: ["sheep milk", "sheep cheese"], offTags: ["en:milk"])
    ]

    private static let eggs: [AllergenItem] = [
        make("eggs", "Eggs", category: "Eggs", keywords: ["egg", "eggs"], offTags: ["en:eggs"]),
        make("albumin", "Albumin", category: "Eggs", keywords: ["albumin", "albumen"], offTags: ["en:eggs"]),
        make("ovalbumin", "Ovalbumin", category: "Eggs", offTags: ["en:eggs"]),
        make("ovomucoid", "Ovomucoid", category: "Eggs", offTags: ["en:eggs"]),
        make("ovomucin", "Ovomucin", category: "Eggs", offTags: ["en:eggs"]),
        make("ovovitellin", "Ovovitellin", category: "Eggs", offTags: ["en:eggs"]),
        make("lysozyme", "Lysozyme", category: "Eggs", offTags: ["en:eggs"]),
        make("mayonnaise", "Mayonnaise", category: "Eggs", keywords: ["mayonnaise", "mayo"], offTags: ["en:eggs"]),
        make("meringue", "Meringue", category: "Eggs", offTags: ["en:eggs"]),
        make("egg-lecithin", "Egg Lecithin", category: "Eggs", keywords: ["egg lecithin"], offTags: ["en:eggs"])
    ]

    private static let treeNuts: [AllergenItem] = [
        make("tree-nuts", "Tree Nuts (General)", category: "Tree Nuts", keywords: ["tree nut", "tree nuts"], offTags: ["en:nuts", "en:tree-nuts"]),
        make("almond", "Almond", category: "Tree Nuts", keywords: ["almond", "almonds", "almond milk", "almond flour"], offTags: ["en:nuts", "en:almonds"]),
        make("brazil-nut", "Brazil Nut", category: "Tree Nuts", keywords: ["brazil nut"], offTags: ["en:nuts"]),
        make("cashew", "Cashew", category: "Tree Nuts", keywords: ["cashew", "cashews"], offTags: ["en:nuts"]),
        make("chestnut", "Chestnut", category: "Tree Nuts", keywords: ["chestnut"], offTags: ["en:nuts"]),
        make("hazelnut", "Hazelnut", category: "Tree Nuts", keywords: ["hazelnut", "filbert"], offTags: ["en:nuts"]),
        make("macadamia", "Macadamia", category: "Tree Nuts", keywords: ["macadamia"], offTags: ["en:nuts"]),
        make("pecan", "Pecan", category: "Tree Nuts", keywords: ["pecan", "pecans"], offTags: ["en:nuts"]),
        make("pine-nut", "Pine Nut", category: "Tree Nuts", keywords: ["pine nut", "pignoli"], offTags: ["en:nuts"]),
        make("pistachio", "Pistachio", category: "Tree Nuts", keywords: ["pistachio"], offTags: ["en:nuts"]),
        make("walnut", "Walnut", category: "Tree Nuts", keywords: ["walnut", "walnuts"], offTags: ["en:nuts"]),
        make("beech-nut", "Beech Nut", category: "Tree Nuts", offTags: ["en:nuts"]),
        make("butternut", "Butternut", category: "Tree Nuts", keywords: ["butternut"], offTags: ["en:nuts"]),
        make("chinquapin", "Chinquapin", category: "Tree Nuts", offTags: ["en:nuts"]),
        make("gianduja", "Gianduja", category: "Tree Nuts", keywords: ["gianduja"], offTags: ["en:nuts"]),
        make("marzipan", "Marzipan", category: "Tree Nuts", keywords: ["marzipan"], offTags: ["en:nuts"]),
        make("nougat-nuts", "Nougat (Nuts)", category: "Tree Nuts", keywords: ["nut nougat"], offTags: ["en:nuts"]),
        make("praline", "Praline", category: "Tree Nuts", keywords: ["praline"], offTags: ["en:nuts"]),
        make("nutella", "Hazelnut Spread", category: "Tree Nuts", keywords: ["nutella", "hazelnut spread"], offTags: ["en:nuts"]),
        make("coconut", "Coconut", category: "Tree Nuts", keywords: ["coconut", "coconut milk", "coconut oil"], offTags: ["en:nuts"])
    ]

    private static let peanutsAndLegumes: [AllergenItem] = [
        make("peanuts", "Peanuts", category: "Legumes", keywords: ["peanut", "peanuts", "groundnut", "arachis"], offTags: ["en:peanuts"]),
        make("soy", "Soy", category: "Legumes", keywords: ["soy", "soya", "soybean"], offTags: ["en:soybeans"]),
        make("tofu", "Tofu", category: "Legumes", keywords: ["tofu"], offTags: ["en:soybeans"]),
        make("tempeh", "Tempeh", category: "Legumes", keywords: ["tempeh"], offTags: ["en:soybeans"]),
        make("edamame", "Edamame", category: "Legumes", keywords: ["edamame"], offTags: ["en:soybeans"]),
        make("miso", "Miso", category: "Legumes", keywords: ["miso"], offTags: ["en:soybeans"]),
        make("soy-sauce", "Soy Sauce", category: "Legumes", keywords: ["soy sauce", "shoyu"], offTags: ["en:soybeans"]),
        make("soy-lecithin", "Soy Lecithin", category: "Legumes", keywords: ["soy lecithin", "e322"], offTags: ["en:soybeans"]),
        make("soy-protein", "Soy Protein", category: "Legumes", keywords: ["soy protein"], offTags: ["en:soybeans"]),
        make("textured-vegetable-protein", "Textured Vegetable Protein", category: "Legumes", keywords: ["textured vegetable protein", "tvp"], offTags: ["en:soybeans"]),
        make("lupin", "Lupin", category: "Legumes", keywords: ["lupin", "lupine"], offTags: ["en:lupin"]),
        make("chickpea", "Chickpea", category: "Legumes", keywords: ["chickpea", "garbanzo", "hummus"], offTags: []),
        make("lentil", "Lentil", category: "Legumes", keywords: ["lentil", "lentils"], offTags: []),
        make("pea-protein", "Pea Protein", category: "Legumes", keywords: ["pea protein"], offTags: []),
        make("green-pea", "Green Pea", category: "Legumes", keywords: ["green pea", "peas"], offTags: []),
        make("black-bean", "Black Bean", category: "Legumes", keywords: ["black bean"], offTags: []),
        make("kidney-bean", "Kidney Bean", category: "Legumes", keywords: ["kidney bean"], offTags: []),
        make("lima-bean", "Lima Bean", category: "Legumes", keywords: ["lima bean"], offTags: []),
        make("navy-bean", "Navy Bean", category: "Legumes", keywords: ["navy bean"], offTags: []),
        make("pinto-bean", "Pinto Bean", category: "Legumes", keywords: ["pinto bean"], offTags: []),
        make("fava-bean", "Fava Bean", category: "Legumes", keywords: ["fava bean", "broad bean"], offTags: []),
        make("carob", "Carob", category: "Legumes", keywords: ["carob"], offTags: [])
    ]

    private static let fish: [AllergenItem] = {
        let names = [
            "Anchovy", "Bass", "Bluefish", "Carp", "Catfish", "Char", "Chub",
            "Cod", "Eel", "Flounder", "Grouper", "Haddock", "Hake", "Halibut",
            "Herring", "Mahi Mahi", "Mackerel", "Marlin", "Monkfish", "Orange Roughy",
            "Perch", "Pike", "Pollock", "Pompano", "Rockfish", "Salmon", "Sardine",
            "Shark", "Smelt", "Snapper", "Sole", "Sturgeon", "Swordfish", "Tilapia",
            "Trout", "Tuna", "Whitefish", "Whiting", "Fish Sauce", "Worcestershire Sauce"
        ]
        return names.map { name in
            let id = name.lowercased().replacingOccurrences(of: " ", with: "-")
            return make(
                id,
                name,
                category: "Fish",
                keywords: [name.lowercased()],
                offTags: name.contains("Sauce") ? ["en:fish"] : ["en:fish"]
            )
        }
    }()

    private static let shellfish: [AllergenItem] = {
        let names = [
            "Shellfish (General)", "Shrimp", "Prawn", "Crab", "Lobster", "Crayfish",
            "Crawfish", "Langoustine", "Krill", "Barnacle", "Scampi", "Soft Shell Crab",
            "Dungeness Crab", "King Crab", "Snow Crab", "Blue Crab", "Hermit Crab",
            "Spiny Lobster", "Rock Lobster", "Freshwater Shrimp", "Tiger Shrimp",
            "White Shrimp", "Brown Shrimp", "Bay Shrimp", "Shrimp Paste"
        ]
        return names.enumerated().map { index, name in
            let id: String
            if index == 0 {
                id = "shellfish"
            } else {
                id = name.lowercased().replacingOccurrences(of: " ", with: "-")
            }
            return make(
                id,
                name,
                category: "Shellfish",
                keywords: [name.lowercased(), "shellfish", "crustacean"],
                offTags: ["en:crustaceans"]
            )
        }
    }()

    private static let molluscs: [AllergenItem] = {
        let names = [
            "Molluscs (General)", "Clam", "Mussel", "Oyster", "Scallop", "Squid",
            "Calamari", "Octopus", "Snail", "Escargot", "Abalone", "Cockle",
            "Whelk", "Cuttlefish", "Periwinkle", "Conch"
        ]
        return names.enumerated().map { index, name in
            let id = index == 0 ? "molluscs" : name.lowercased().replacingOccurrences(of: " ", with: "-")
            return make(
                id,
                name,
                category: "Molluscs",
                keywords: [name.lowercased(), "mollusc", "mollusk"],
                offTags: ["en:molluscs"]
            )
        }
    }()

    private static let glutenAndGrains: [AllergenItem] = [
        make("wheat", "Wheat", category: "Gluten & Grains", keywords: ["wheat", "flour"], offTags: ["en:gluten", "en:wheat"]),
        make("gluten", "Gluten", category: "Gluten & Grains", keywords: ["gluten", "vital wheat gluten"], offTags: ["en:gluten"]),
        make("barley", "Barley", category: "Gluten & Grains", keywords: ["barley", "malt"], offTags: ["en:gluten"]),
        make("rye", "Rye", category: "Gluten & Grains", keywords: ["rye"], offTags: ["en:gluten"]),
        make("oats", "Oats", category: "Gluten & Grains", keywords: ["oats", "oatmeal", "oat flour"], offTags: ["en:gluten"]),
        make("spelt", "Spelt", category: "Gluten & Grains", keywords: ["spelt"], offTags: ["en:gluten", "en:wheat"]),
        make("kamut", "Kamut", category: "Gluten & Grains", keywords: ["kamut"], offTags: ["en:gluten", "en:wheat"]),
        make("triticale", "Triticale", category: "Gluten & Grains", keywords: ["triticale"], offTags: ["en:gluten"]),
        make("semolina", "Semolina", category: "Gluten & Grains", keywords: ["semolina"], offTags: ["en:gluten", "en:wheat"]),
        make("farina", "Farina", category: "Gluten & Grains", keywords: ["farina"], offTags: ["en:gluten", "en:wheat"]),
        make("bulgur", "Bulgur", category: "Gluten & Grains", keywords: ["bulgur"], offTags: ["en:gluten", "en:wheat"]),
        make("durum", "Durum", category: "Gluten & Grains", keywords: ["durum"], offTags: ["en:gluten", "en:wheat"]),
        make("einkorn", "Einkorn", category: "Gluten & Grains", keywords: ["einkorn"], offTags: ["en:gluten"]),
        make("emmer", "Emmer", category: "Gluten & Grains", keywords: ["emmer"], offTags: ["en:gluten"]),
        make("couscous", "Couscous", category: "Gluten & Grains", keywords: ["couscous"], offTags: ["en:gluten"]),
        make("seitan", "Seitan", category: "Gluten & Grains", keywords: ["seitan"], offTags: ["en:gluten"]),
        make("corn", "Corn", category: "Gluten & Grains", keywords: ["corn", "maize", "cornstarch", "corn syrup"], offTags: []),
        make("rice", "Rice", category: "Gluten & Grains", keywords: ["rice", "rice flour", "rice starch"], offTags: []),
        make("quinoa", "Quinoa", category: "Gluten & Grains", keywords: ["quinoa"], offTags: []),
        make("buckwheat", "Buckwheat", category: "Gluten & Grains", keywords: ["buckwheat"], offTags: []),
        make("millet", "Millet", category: "Gluten & Grains", keywords: ["millet"], offTags: []),
        make("amaranth", "Amaranth", category: "Gluten & Grains", keywords: ["amaranth"], offTags: []),
        make("teff", "Teff", category: "Gluten & Grains", keywords: ["teff"], offTags: []),
        make("sorghum", "Sorghum", category: "Gluten & Grains", keywords: ["sorghum"], offTags: [])
    ]

    private static let seeds: [AllergenItem] = [
        make("sesame", "Sesame", category: "Seeds", keywords: ["sesame", "tahini", "sesame oil"], offTags: ["en:sesame-seeds"]),
        make("sunflower-seed", "Sunflower Seed", category: "Seeds", keywords: ["sunflower", "sunflower seed", "sunflower oil"], offTags: []),
        make("poppy-seed", "Poppy Seed", category: "Seeds", keywords: ["poppy seed"], offTags: []),
        make("pumpkin-seed", "Pumpkin Seed", category: "Seeds", keywords: ["pumpkin seed", "pepita"], offTags: []),
        make("chia-seed", "Chia Seed", category: "Seeds", keywords: ["chia"], offTags: []),
        make("flax-seed", "Flax Seed", category: "Seeds", keywords: ["flax", "linseed"], offTags: []),
        make("hemp-seed", "Hemp Seed", category: "Seeds", keywords: ["hemp seed"], offTags: []),
        make("mustard-seed", "Mustard Seed", category: "Seeds", keywords: ["mustard seed"], offTags: ["en:mustard"]),
        make("cottonseed", "Cottonseed", category: "Seeds", keywords: ["cottonseed"], offTags: []),
        make("safflower", "Safflower", category: "Seeds", keywords: ["safflower"], offTags: []),
        make("nigella-seed", "Nigella Seed", category: "Seeds", keywords: ["nigella", "black seed"], offTags: []),
        make("caraway-seed", "Caraway Seed", category: "Seeds", keywords: ["caraway"], offTags: [])
    ]

    private static let fruits: [AllergenItem] = {
        let names = [
            "Apple", "Apricot", "Avocado", "Banana", "Blueberry", "Cherry",
            "Coconut Fruit", "Cranberry", "Date", "Fig", "Grape", "Grapefruit",
            "Kiwi", "Lemon", "Lime", "Lychee", "Mango", "Melon", "Cantaloupe",
            "Honeydew", "Watermelon", "Nectarine", "Orange", "Papaya", "Peach",
            "Pear", "Persimmon", "Pineapple", "Plum", "Pomegranate", "Raspberry",
            "Strawberry", "Tangerine", "Tomato", "Passion Fruit", "Dragon Fruit",
            "Star Fruit", "Guava", "Plantain", "Citrus (General)", "Stone Fruit (General)", "Berry (General)"
        ]
        return names.map { name in
            let id = name.lowercased().replacingOccurrences(of: " ", with: "-").replacingOccurrences(of: "(", with: "").replacingOccurrences(of: ")", with: "")
            return make(id, name, category: "Fruits", keywords: [name.lowercased().components(separatedBy: " (").first ?? name.lowercased()])
        }
    }()

    private static let vegetables: [AllergenItem] = {
        let names = [
            "Celery", "Celeriac", "Carrot", "Potato", "Sweet Potato", "Bell Pepper",
            "Chili Pepper", "Jalapeño", "Onion", "Garlic", "Leek", "Shallot",
            "Chive", "Scallion", "Broccoli", "Cauliflower", "Cabbage", "Brussels Sprouts",
            "Kale", "Spinach", "Lettuce", "Cucumber", "Zucchini", "Eggplant",
            "Asparagus", "Artichoke", "Beet", "Mushroom", "Corn Vegetable", "Nightshade (General)"
        ]
        return names.map { name in
            let id = name.lowercased().replacingOccurrences(of: " ", with: "-").replacingOccurrences(of: "(", with: "").replacingOccurrences(of: ")", with: "")
            let keywords: [String]
            if name == "Celery" {
                keywords = ["celery", "celeriac"]
            } else if name == "Nightshade (General)" {
                keywords = ["nightshade", "tomato", "potato", "eggplant", "pepper"]
            } else {
                keywords = [name.lowercased().components(separatedBy: " (").first ?? name.lowercased()]
            }
            let offTags = name == "Celery" ? ["en:celery"] : []
            return make(id, name, category: "Vegetables", keywords: keywords, offTags: offTags)
        }
    }()

    private static let spicesAndHerbs: [AllergenItem] = {
        let names = [
            "Mustard", "Coriander", "Cumin", "Turmeric", "Paprika", "Cinnamon",
            "Nutmeg", "Clove", "Ginger", "Black Pepper", "White Pepper", "Cayenne",
            "Oregano", "Basil", "Thyme", "Rosemary", "Sage", "Parsley", "Dill",
            "Fennel", "Anise", "Cardamom", "Bay Leaf", "Curry", "Curry Powder"
        ]
        return names.map { name in
            let id = name.lowercased().replacingOccurrences(of: " ", with: "-")
            let offTags = name == "Mustard" ? ["en:mustard"] : []
            return make(id, name, category: "Spices & Herbs", keywords: [name.lowercased()], offTags: offTags)
        }
    }()

    private static let additives: [AllergenItem] = [
        make("sulphites", "Sulphites", category: "Additives", keywords: ["sulphite", "sulfite", "sulphur dioxide", "sulfur dioxide", "e220", "e221", "e222", "e223", "e224", "e225", "e226", "e227", "e228"], offTags: ["en:sulphur-dioxide-and-sulphites"]),
        make("msg", "MSG", category: "Additives", keywords: ["msg", "monosodium glutamate", "e621"], offTags: []),
        make("benzoates", "Benzoates", category: "Additives", keywords: ["benzoate", "benzoic acid", "e210", "e211"], offTags: []),
        make("nitrates", "Nitrates", category: "Additives", keywords: ["nitrate", "nitrite", "e250", "e251"], offTags: []),
        make("tartrazine", "Tartrazine", category: "Additives", keywords: ["tartrazine", "e102", "yellow 5"], offTags: []),
        make("annatto", "Annatto", category: "Additives", keywords: ["annatto", "e160b"], offTags: []),
        make("carmine", "Carmine", category: "Additives", keywords: ["carmine", "cochineal", "e120"], offTags: []),
        make("guar-gum", "Guar Gum", category: "Additives", keywords: ["guar gum", "e412"], offTags: []),
        make("xanthan-gum", "Xanthan Gum", category: "Additives", keywords: ["xanthan gum", "e415"], offTags: []),
        make("carrageenan", "Carrageenan", category: "Additives", keywords: ["carrageenan", "e407"], offTags: []),
        make("gelatin", "Gelatin", category: "Additives", keywords: ["gelatin", "gelatine"], offTags: []),
        make("pectin", "Pectin", category: "Additives", keywords: ["pectin", "e440"], offTags: []),
        make("agar", "Agar", category: "Additives", keywords: ["agar"], offTags: []),
        make("bha", "BHA", category: "Additives", keywords: ["bha", "e320"], offTags: []),
        make("bht", "BHT", category: "Additives", keywords: ["bht", "e321"], offTags: []),
        make("tbhq", "TBHQ", category: "Additives", keywords: ["tbhq", "e319"], offTags: []),
        make("aspartame", "Aspartame", category: "Additives", keywords: ["aspartame", "e951"], offTags: []),
        make("sucralose", "Sucralose", category: "Additives", keywords: ["sucralose", "e955"], offTags: []),
        make("saccharin", "Saccharin", category: "Additives", keywords: ["saccharin", "e954"], offTags: []),
        make("acesulfame-k", "Acesulfame K", category: "Additives", keywords: ["acesulfame", "e950"], offTags: []),
        make("yeast", "Yeast", category: "Additives", keywords: ["yeast", "brewer's yeast"], offTags: []),
        make("vinegar", "Vinegar", category: "Additives", keywords: ["vinegar"], offTags: []),
        make("citric-acid", "Citric Acid", category: "Additives", keywords: ["citric acid", "e330"], offTags: [])
    ]

    private static let meats: [AllergenItem] = [
        make("beef", "Beef", category: "Meat", keywords: ["beef", "steak", "veal"], offTags: []),
        make("pork", "Pork", category: "Meat", keywords: ["pork", "bacon", "ham", "prosciutto"], offTags: []),
        make("chicken", "Chicken", category: "Meat", keywords: ["chicken", "poultry"], offTags: []),
        make("turkey", "Turkey", category: "Meat", keywords: ["turkey"], offTags: []),
        make("duck", "Duck", category: "Meat", keywords: ["duck"], offTags: []),
        make("lamb", "Lamb", category: "Meat", keywords: ["lamb", "mutton"], offTags: []),
        make("goat-meat", "Goat Meat", category: "Meat", keywords: ["goat meat", "chevon"], offTags: []),
        make("venison", "Venison", category: "Meat", keywords: ["venison", "deer"], offTags: []),
        make("rabbit", "Rabbit", category: "Meat", keywords: ["rabbit"], offTags: []),
        make("gelatin-pork", "Pork Gelatin", category: "Meat", keywords: ["pork gelatin"], offTags: [])
    ]

    private static let sweeteners: [AllergenItem] = [
        make("honey", "Honey", category: "Sweeteners", keywords: ["honey"], offTags: []),
        make("maple-syrup", "Maple Syrup", category: "Sweeteners", keywords: ["maple syrup"], offTags: []),
        make("agave", "Agave", category: "Sweeteners", keywords: ["agave"], offTags: []),
        make("stevia", "Stevia", category: "Sweeteners", keywords: ["stevia"], offTags: []),
        make("molasses", "Molasses", category: "Sweeteners", keywords: ["molasses"], offTags: []),
        make("high-fructose-corn-syrup", "High Fructose Corn Syrup", category: "Sweeteners", keywords: ["high fructose corn syrup", "hfcs"], offTags: []),
        make("dextrose", "Dextrose", category: "Sweeteners", keywords: ["dextrose"], offTags: []),
        make("fructose", "Fructose", category: "Sweeteners", keywords: ["fructose"], offTags: [])
    ]

    private static let other: [AllergenItem] = [
        make("latex-fruit", "Latex-Fruit Syndrome", category: "Other", keywords: ["latex fruit", "banana", "avocado", "kiwi"], offTags: []),
        make("alpha-gal", "Alpha-Gal (Red Meat)", category: "Other", keywords: ["alpha-gal", "red meat allergy"], offTags: []),
        make("histamine", "Histamine", category: "Other", keywords: ["histamine"], offTags: []),
        make("tyramine", "Tyramine", category: "Other", keywords: ["tyramine"], offTags: []),
        make("caffeine", "Caffeine", category: "Other", keywords: ["caffeine", "coffee"], offTags: []),
        make("chocolate", "Chocolate", category: "Other", keywords: ["chocolate", "cocoa", "cacao"], offTags: []),
        make("food-dye-red-40", "Red 40", category: "Other", keywords: ["red 40", "allura red", "e129"], offTags: []),
        make("food-dye-yellow-5", "Yellow 5", category: "Other", keywords: ["yellow 5", "tartrazine"], offTags: []),
        make("food-dye-blue-1", "Blue 1", category: "Other", keywords: ["blue 1", "brilliant blue"], offTags: []),
        make("nickel", "Nickel", category: "Other", keywords: ["nickel"], offTags: []),
        make("salicylates", "Salicylates", category: "Other", keywords: ["salicylate"], offTags: []),
        make("amines", "Amines", category: "Other", keywords: ["amine", "amines"], offTags: []),
        make("pollen-food", "Pollen-Food Syndrome", category: "Other", keywords: ["oral allergy", "pollen food"], offTags: []),
        make("beer", "Beer", category: "Other", keywords: ["beer"], offTags: ["en:gluten"]),
        make("wine", "Wine", category: "Other", keywords: ["wine", "sulfites"], offTags: ["en:sulphur-dioxide-and-sulphites"])
    ]

    private static let bakedGoods: [AllergenItem] = {
        let names = [
            "Bread", "White Bread", "Whole Wheat Bread", "Sourdough", "Bagel", "Croissant",
            "Muffin", "Cookie", "Brownie", "Cake", "Pie Crust", "Pizza Dough", "Pasta",
            "Noodles", "Ramen", "Tortilla", "Pita", "Cracker", "Pretzel", "Waffle", "Pancake"
        ]
        return names.map { name in
            make(
                name.lowercased().replacingOccurrences(of: " ", with: "-"),
                name,
                category: "Baked Goods",
                keywords: [name.lowercased(), "wheat", "gluten", "flour"],
                offTags: ["en:gluten"]
            )
        }
    }()

    private static let oilsAndFats: [AllergenItem] = {
        let names = [
            "Canola Oil", "Vegetable Oil", "Olive Oil", "Palm Oil", "Peanut Oil",
            "Sesame Oil", "Coconut Oil", "Corn Oil", "Soybean Oil", "Sunflower Oil",
            "Safflower Oil", "Avocado Oil", "Grapeseed Oil", "Cottonseed Oil", "Lard", "Shortening"
        ]
        return names.map { name in
            let id = name.lowercased().replacingOccurrences(of: " ", with: "-")
            var offTags: [String] = []
            if name.contains("Peanut") { offTags = ["en:peanuts"] }
            if name.contains("Sesame") { offTags = ["en:sesame-seeds"] }
            if name.contains("Soybean") { offTags = ["en:soybeans"] }
            return make(id, name, category: "Oils & Fats", keywords: [name.lowercased()], offTags: offTags)
        }
    }()

    private static let beverages: [AllergenItem] = {
        let names = [
            "Coffee", "Tea", "Green Tea", "Black Tea", "Chamomile Tea", "Energy Drink",
            "Soda", "Cola", "Root Beer", "Ginger Ale", "Lemonade", "Fruit Juice",
            "Apple Juice", "Orange Juice", "Coconut Water", "Almond Milk", "Oat Milk",
            "Soy Milk", "Rice Milk", "Kombucha", "Smoothie", "Protein Shake"
        ]
        return names.map { name in
            let id = name.lowercased().replacingOccurrences(of: " ", with: "-")
            var offTags: [String] = []
            if name.contains("Almond") { offTags = ["en:nuts"] }
            if name.contains("Oat") { offTags = ["en:gluten"] }
            if name.contains("Soy") { offTags = ["en:soybeans"] }
            return make(id, name, category: "Beverages", keywords: [name.lowercased()], offTags: offTags)
        }
    }()

    private static let mushrooms: [AllergenItem] = {
        let names = [
            "Button Mushroom", "Portobello", "Shiitake", "Oyster Mushroom", "Enoki",
            "Maitake", "Chanterelle", "Morel", "Porcini", "Cremini", "King Oyster", "Wood Ear"
        ]
        return names.map { name in
            make(
                name.lowercased().replacingOccurrences(of: " ", with: "-"),
                name,
                category: "Mushrooms",
                keywords: [name.lowercased(), "mushroom"]
            )
        }
    }()

    private static let internationalFoods: [AllergenItem] = {
        let names = [
            "Sushi", "Sashimi", "Tempura", "Miso Soup", "Kimchi", "Tofu Skin",
            "Oyster Sauce", "Hoisin Sauce", "Teriyaki Sauce",
            "Pesto", "Hummus", "Tahini", "Falafel", "Naan", "Chapati", "Tortilla Chip",
            "Corn Chip", "Potato Chip", "Popcorn", "Granola", "Trail Mix", "Protein Bar",
            "Energy Bar", "Chocolate Bar", "Ice Cream", "Frozen Yogurt", "Sherbet",
            "Pudding", "Jello", "Marshmallow", "Graham Cracker", "Cereal", "Oatmeal",
            "Grits", "Polenta", "Risotto", "Paella", "Fried Rice", "Spring Roll",
            "Egg Roll", "Dumpling", "Wonton", "Pho", "Ramen Broth", "Bone Broth",
            "Gravy", "Bouillon", "Stock Cube", "Salad Dressing", "Ranch Dressing",
            "Caesar Dressing", "BBQ Sauce", "Hot Sauce", "Sriracha", "Salsa", "Guacamole"
        ]
        return names.map { name in
            make(
                name.lowercased().replacingOccurrences(of: " ", with: "-"),
                name,
                category: "Prepared Foods",
                keywords: [name.lowercased()]
            )
        }
    }()
}
