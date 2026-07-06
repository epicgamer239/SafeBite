# SafeBite

SafeBite is an iOS allergy app that helps you quickly check whether packaged food is safe for your specific allergen profile. Scan a product barcode, look it up in [Open Food Facts](https://world.openfoodfacts.org), and get a clear answer based on the allergens you have chosen.

## Features

### Quick Actions home screen
The app opens to a card-based home screen inspired by modern retail scanner apps. Each card launches a feature:

| Action | Status |
|--------|--------|
| **Barcode Scanner** | Available |
| Photo Label Scan | Coming soon |
| Scan History | Coming soon |
| Safe Foods List | Coming soon |
| Allergy Insights | Coming soon |

### Barcode scanner (Sam's Club Scan & Go style)
- Full-screen live camera preview
- Yellow corner-bracket viewfinder with a pulsing scan line
- On scan: product lookup runs automatically
- Bottom panel slides up with product image, name, and allergen status
- Tap the panel for full details, or **Scan another item** to keep going

### Searchable allergen profile (300+ allergens)
Instead of a fixed checklist, you build a personal profile by searching a large allergen database:

- Search by name, category, or related keywords (e.g. `almond`, `whey`, `sulphite`)
- Browse **Popular Allergens** for common picks (milk, peanuts, wheat, shellfish, etc.)
- Add allergens with **+**, remove with swipe-to-delete
- Selections are saved locally and persist between launches

Categories include dairy, eggs, tree nuts, legumes, fish, shellfish, molluscs, gluten & grains, seeds, fruits, vegetables, spices, additives, meats, baked goods, oils, beverages, mushrooms, and prepared foods.

### Personalized allergen analysis
When you scan a product, SafeBite only checks **your** selected allergens. For each one it looks at:

1. **Label data** — Open Food Facts `allergens_tags` (most reliable)
2. **Trace warnings** — `traces_tags` for cross-contamination
3. **Ingredient text** — keyword matching when label data is incomplete

Results are color-coded:
- **Green** — None of your tracked allergens found
- **Orange** — May contain traces
- **Red** — Contains one or more of your allergens

## Requirements

- Xcode 16+
- iOS 18.6+ (iPhone)
- Camera access for barcode scanning (physical device recommended; simulator has limited camera support)

## Getting started

1. Clone the repository:
   ```bash
   git clone <repo-url>
   cd SafeBite
   ```

2. Open the project in Xcode:
   ```bash
   open SafeBite.xcodeproj
   ```

3. Select your iPhone as the run destination and press **Run** (⌘R).

4. On first launch, set up your allergen profile (search and add what you are allergic to).

5. Tap **Barcode Scanner** on the home screen and point at a product barcode.

### Try it without a physical product
During development you can test the lookup pipeline with a known Open Food Facts barcode, for example:

- **Goldfish Cheddar Crackers** — `0014100075233`

## Project structure

```
SafeBite/
├── SafeBiteApp.swift              # App entry point
├── ContentView.swift              # Home screen with Quick Actions
├── Models/
│   ├── Allergen.swift             # Detection types & allergen item helpers
│   ├── AllergenDatabase.swift     # 300+ searchable allergen catalog
│   └── FoodProduct.swift          # Product & API response models
├── Services/
│   ├── AllergenAnalyzer.swift     # Matches products against user allergens
│   ├── AllergenPreferencesStore.swift  # Persists user's allergen profile
│   └── OpenFoodFactsService.swift # Fetches product data by barcode
├── ViewModels/
│   └── ScanViewModel.swift        # Scan → lookup → result flow
└── Views/
    ├── AllergenSettingsView.swift # Searchable allergen profile UI
    ├── BarcodeScannerScreen.swift # Scanner screen with bottom result panel
    ├── BarcodeScannerView.swift   # AVFoundation camera + barcode detection
    ├── ProductResultView.swift    # Full allergen result details
    └── Components/
        ├── QuickActionCard.swift
        ├── ScannerViewfinderOverlay.swift
        └── ScanResultBottomPanel.swift
```

## How it works

```
┌─────────────┐     barcode      ┌──────────────────────┐
│   Camera    │ ───────────────► │  Open Food Facts API │
│  (AVFoundation)                │  /api/v2/product/... │
└─────────────┘                  └──────────┬───────────┘
                                            │
                                            ▼
                                 ┌──────────────────────┐
                                 │   AllergenAnalyzer   │
                                 │  (tags + ingredients)│
                                 └──────────┬───────────┘
                                            │
              ┌─────────────────────────────┼─────────────────────────────┐
              ▼                             ▼                             ▼
     User allergen profile          Product allergens_tags          ingredients_text
     (AllergenPreferencesStore)     traces_tags                     keyword search
```

## Data sources & limitations

- Product data comes from **[Open Food Facts](https://world.openfoodfacts.org)** — a free, crowd-sourced food database.
- Coverage varies by product and region; some barcodes return no result.
- Ingredient and allergen data may be incomplete or out of date.
- **Always verify against the physical package** before eating, especially for severe allergies.

SafeBite is a decision-support tool, not medical advice.

## Privacy

- Allergen preferences are stored locally on device (`UserDefaults`).
- Barcode lookups send only the barcode to Open Food Facts over HTTPS.
- No account or sign-in required.

## License

This project is provided as-is for personal and educational use. Open Food Facts data is available under the [Open Database License (ODbL)](https://opendatacommons.org/licenses/odbl/).
