//
//  ConstitutionApp.swift
//  Constitution
//
//  Created by Travis Brown on 9/12/25.
//

import SwiftUI

@main
struct ConstitutionApp: App {
    @AppStorage("darkMode") private var darkMode = false
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(darkMode ? .dark : .light)
        }
    }
}
