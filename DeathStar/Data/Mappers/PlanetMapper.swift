//
//  PlanetMapper.swift
//  DeathStar
//
//  Created by chamara on 2026-03-27.
//
import Foundation

extension PlanetDTO {
    nonisolated func toPersistentRecord(displayOrder: Int) -> PersistentPlanetRecord {
        PersistentPlanetRecord(
            displayOrder: displayOrder,
            name: name,
            rotationPeriod: rotationPeriod,
            orbitalPeriod: orbitalPeriod,
            diameter: diameter,
            climate: climate,
            gravity: gravity,
            terrain: terrain,
            surfaceWater: surfaceWater,
            population: population,
            residents: residents,
            films: films,
            created: created,
            edited: edited,
            url: url
        )
    }
}

extension PersistentPlanetRecord {
    nonisolated func toEntity() -> Planet {
        Planet(
            name: name,
            rotationPeriod: rotationPeriod,
            orbitalPeriod: orbitalPeriod,
            diameter: diameter,
            climate: climate,
            gravity: gravity,
            terrain: terrain,
            surfaceWater: surfaceWater,
            population: population,
            residents: residents,
            films: films,
            created: created,
            edited: edited,
            url: url
        )
    }
}
