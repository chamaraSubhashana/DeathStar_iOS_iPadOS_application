//
//  PersistantPlanet.swift
//  DeathStar
//
//  Created by chamara on 2026-03-27.
//
import Foundation
import SwiftData

@Model
nonisolated final class PersistentPlanet {
    var displayOrder: Int
    var name: String
    var rotationPeriod: String
    var orbitalPeriod: String
    var diameter: String
    var climate: String
    var gravity: String
    var terrain: String
    var surfaceWater: String
    var population: String
    var residents: [String]
    var films: [String]
    var created: String
    var edited: String
    @Attribute(.unique) var url: String

    init(
        displayOrder: Int,
        name: String,
        rotationPeriod: String,
        orbitalPeriod: String,
        diameter: String,
        climate: String,
        gravity: String,
        terrain: String,
        surfaceWater: String,
        population: String,
        residents: [String],
        films: [String],
        created: String,
        edited: String,
        url: String
    ) {
        self.displayOrder = displayOrder
        self.name = name
        self.rotationPeriod = rotationPeriod
        self.orbitalPeriod = orbitalPeriod
        self.diameter = diameter
        self.climate = climate
        self.gravity = gravity
        self.terrain = terrain
        self.surfaceWater = surfaceWater
        self.population = population
        self.residents = residents
        self.films = films
        self.created = created
        self.edited = edited
        self.url = url
    }
}

nonisolated struct PersistentPlanetRecord: Equatable, Sendable {
    let displayOrder: Int
    let name: String
    let rotationPeriod: String
    let orbitalPeriod: String
    let diameter: String
    let climate: String
    let gravity: String
    let terrain: String
    let surfaceWater: String
    let population: String
    let residents: [String]
    let films: [String]
    let created: String
    let edited: String
    let url: String
}

extension PersistentPlanet {
    convenience init(record: PersistentPlanetRecord) {
        self.init(
            displayOrder: record.displayOrder,
            name: record.name,
            rotationPeriod: record.rotationPeriod,
            orbitalPeriod: record.orbitalPeriod,
            diameter: record.diameter,
            climate: record.climate,
            gravity: record.gravity,
            terrain: record.terrain,
            surfaceWater: record.surfaceWater,
            population: record.population,
            residents: record.residents,
            films: record.films,
            created: record.created,
            edited: record.edited,
            url: record.url
        )
    }

    func toRecord() -> PersistentPlanetRecord {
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
