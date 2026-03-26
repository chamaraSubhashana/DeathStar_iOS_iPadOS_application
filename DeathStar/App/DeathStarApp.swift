//
//  DeathStarApp.swift
//  DeathStar
//
//  Created by chamara on 2026-03-26.
//

import SwiftUI

@main
struct DeathStarApp: App {
    init() {
        RegisterDI.register()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        
    }
}
