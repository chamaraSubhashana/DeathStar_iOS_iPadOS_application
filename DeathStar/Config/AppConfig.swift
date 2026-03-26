//
//  AppConfig.swift
//  DeathStar
//
//  Created by chamara on 2026-03-26.
//
import Foundation

enum AppScheme: String, CaseIterable {
    case prod
    case dev
    case mock
}

nonisolated final class AppConfig: Sendable {
    
    static let shared = AppConfig()
    
    var apiBaseURL: String {
        guard let value = Bundle.main.infoDictionary?["API_BASE_URL"] as? String else {
            fatalError("API_BASE_URL not found in Info.plist")
        }
        return value
    }
    
    var scheme: AppScheme {
        guard let value = Bundle.main.infoDictionary?["SCHEMA"] as? String else {
            fatalError("SCHEMA not found in Info.plist")
        }

        guard let appScheme = AppScheme.allCases.first(where: { $0.rawValue.uppercased() == value }) else {
            fatalError("Scheme not found")
        }
        
        return appScheme
    }
    
    var appVersion: String {
        if let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String,
           let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String {
            return "\(version)+\(build)"
        }
        
        fatalError("Version not found in Info.plist")
    }
    
    var debugEnabled: Bool {
        guard let value = Bundle.main.infoDictionary?["DEBUG_ENABLED"] as? String else {
            #if DEBUG
            return true
            #else
            return false
            #endif
        }
        return value == "YES"
    }
}
