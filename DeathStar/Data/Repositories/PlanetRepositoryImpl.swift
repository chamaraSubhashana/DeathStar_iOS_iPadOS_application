//
//  PlanetRepositoryImpl.swift
//  DeathStar
//
//  Created by chamara on 2026-03-27.
//
import Foundation

nonisolated final class PlanetRepositoryImpl: PlanetRepository {
    private let planetService: any PlanetService
    private let persistenceService: PlanetPersistenceService

    init(
        planetService: any PlanetService,
        persistenceService: PlanetPersistenceService
    ) {
        self.planetService = planetService
        self.persistenceService = persistenceService
    }

    func getAllPlanets(forceRefresh: Bool = false) async throws -> [Planet] {
        let cachedPlanets = try await persistenceService.fetchAllPlanets()

        if forceRefresh || cachedPlanets.isEmpty {
            let response = try await planetService.getAllPlanets()
            let records = response.enumerated().map { index, planet in
                planet.toPersistentRecord(displayOrder: index)
            }

            try await persistenceService.replacePlanets(with: records)
        }

        let storedPlanets = try await persistenceService.fetchAllPlanets()
        return storedPlanets.map { $0.toEntity() }
    }
}
