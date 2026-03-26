//
//  PlanetPersistenceService.swift
//  DeathStar
//
//  Created by chamara on 2026-03-27.
//
import Foundation
import SwiftData

@ModelActor
actor PlanetPersistenceService {
    func fetchAllPlanets() throws -> [PersistentPlanetRecord] {
        let descriptor = FetchDescriptor<PersistentPlanet>(
            sortBy: [
                SortDescriptor(\.displayOrder),
                SortDescriptor(\.name)
            ]
        )

        return try modelContext.fetch(descriptor).map { $0.toRecord() }
    }

    func replacePlanets(with planets: [PersistentPlanetRecord]) throws {
        let existingPlanets = try modelContext.fetch(FetchDescriptor<PersistentPlanet>())

        for planet in existingPlanets {
            modelContext.delete(planet)
        }

        for planet in planets {
            modelContext.insert(PersistentPlanet(record: planet))
        }

        if modelContext.hasChanges {
            try modelContext.save()
        }
    }
}
