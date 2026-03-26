//
//  GetAllPlanetsUseCase.swift
//  DeathStar
//
//  Created by chamara on 2026-03-27.
//
import Foundation

nonisolated protocol GetAllPlanetsUseCase: Sendable {
    func execute(forceRefresh: Bool) async throws -> [Planet]
}

extension GetAllPlanetsUseCase {
    func execute() async throws -> [Planet] {
        try await execute(forceRefresh: false)
    }
}

nonisolated final class DefaultGetAllPlanetsUseCase: GetAllPlanetsUseCase {
    private let planetRepository: any PlanetRepository

    init(planetRepository: any PlanetRepository) {
        self.planetRepository = planetRepository
    }

    func execute(forceRefresh: Bool) async throws -> [Planet] {
        try await planetRepository.getAllPlanets(forceRefresh: forceRefresh)
    }
}
