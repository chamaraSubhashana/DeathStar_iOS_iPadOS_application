//
//  AppRoute.swift
//  DeathStar
//
//  Created by chamara on 2026-03-26.
//
import SwiftUI

enum AppRoute: Hashable {
    case none
    case splashScreen
    case homeScreen
    
    var description: String {
        switch self {
        case .splashScreen: return "Splash"
        case .homeScreen: return "Home"
        case .none: return "None"
        }
    }
}

enum AppSheet: Hashable, Identifiable {
    var id: Int { hashValue }
    case none
    case aboutSheet
    
    var description: String {
        switch self {
        case .aboutSheet: return "About"
        case .none: return "None"
        }
    }
}

enum NavigationSource: Hashable {
    case fromSheet(AppSheet)
    case fromScreen(AppRoute)
}
