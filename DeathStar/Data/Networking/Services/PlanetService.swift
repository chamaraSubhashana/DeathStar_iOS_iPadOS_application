//
//  PlanetService.swift
//  DeathStar
//
//  Created by chamara on 2026-03-27.
//
import Foundation

protocol PlanetService {
    func getAllPlanets() async throws -> PlanetsResponse
}

class PlanetServiceImpl: PlanetService {
    private let apiClient: APIClient
    
    init(apiClient: APIClient) {
        self.apiClient = apiClient
    }
    
    func getAllPlanets() async throws -> PlanetsResponse {
        try await apiClient.get(path: APIEndPoint.getAllPlanets, responseType: PlanetsResponse.self)
    }
}
