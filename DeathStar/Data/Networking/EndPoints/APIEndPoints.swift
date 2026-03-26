//
//  APIEndPoints.swift
//  DeathStar
//
//  Created by chamara on 2026-03-27.
//
import Foundation

nonisolated enum APIEndPoint: Equatable, Sendable {
    
    static let baseURL: String = {
        AppConfig.shared.apiBaseURL
    }()
    
    case getAllPlanets
    
    var isPublic: Bool {
        switch self {
        case .getAllPlanets:
            return true
        }
    }
    
    var url: URL {
        switch self {
        case .getAllPlanets:
            return URL(string: "\(APIEndPoint.baseURL)/planets")!
        }
    }
}
