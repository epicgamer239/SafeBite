//
//  SafeBiteApp.swift
//  SafeBite
//
//  Created by Shail Shah on 7/6/26.
//

import SwiftUI

@main
struct SafeBiteApp: App {
    @State private var allergenPreferences = AllergenPreferencesStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(allergenPreferences)
        }
    }
}
