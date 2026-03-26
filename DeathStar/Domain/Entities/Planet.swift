//
//  Planet.swift
//  DeathStar
//
//  Created by chamara on 2026-03-27.
//
import Foundation

nonisolated struct Planet: Identifiable, Equatable, Sendable {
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

    var id: String { url }
}
