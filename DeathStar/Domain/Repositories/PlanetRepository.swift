//
//  PlanetRepository.swift
//  DeathStar
//
//  Created by chamara on 2026-03-27.
//
import Foundation

nonisolated protocol PlanetRepository: Sendable {
    func getAllPlanets(forceRefresh: Bool) async throws -> [Planet]
}

extension PlanetRepository {
    func getAllPlanets() async throws -> [Planet] {
        try await getAllPlanets(forceRefresh: false)
    }
}
