//
//  DeathStarTests.swift
//  DeathStarTests
//
//  Created by chamara on 2026-03-26.
//

import Foundation
import SwiftData
import Testing
@testable import DeathStar

struct DeathStarTests {

    @MainActor
    @Test("Repository returns cached planets without calling the API")
    func repositoryUsesCachedPlanetsWhenAvailable() async throws {
        let persistenceService = try makePersistenceService()
        try await persistenceService.replacePlanets(with: [
            makeRecord(name: "Cached Naboo", displayOrder: 0)
        ])

        let planetService = PlanetServiceSpy(response: [
            makeDTO(name: "Remote Tatooine")
        ])
        let repository = PlanetRepositoryImpl(
            planetService: planetService,
            persistenceService: persistenceService
        )

        let planets = try await repository.getAllPlanets()

        #expect(planets.map(\.name) == ["Cached Naboo"])
        #expect(planetService.callCount == 0)
    }

    @MainActor
    @Test("Repository force refresh replaces cached planets with API data")
    func repositoryForceRefreshReplacesCache() async throws {
        let persistenceService = try makePersistenceService()
        try await persistenceService.replacePlanets(with: [
            makeRecord(name: "Old Cache", displayOrder: 0)
        ])

        let planetService = PlanetServiceSpy(response: [
            makeDTO(name: "Alderaan"),
            makeDTO(name: "Tatooine")
        ])
        let repository = PlanetRepositoryImpl(
            planetService: planetService,
            persistenceService: persistenceService
        )

        let planets = try await repository.getAllPlanets(forceRefresh: true)
        let storedPlanets = try await persistenceService.fetchAllPlanets()

        #expect(planetService.callCount == 1)
        #expect(planets.map(\.name) == ["Alderaan", "Tatooine"])
        #expect(storedPlanets.map(\.name) == ["Alderaan", "Tatooine"])
    }

    @Test("Use case execute() forwards false for force refresh")
    func useCaseExecuteDefaultsToCachedRead() async throws {
        let repository = PlanetRepositorySpy(planets: [
            makePlanet(name: "Tatooine")
        ])
        let useCase: any GetAllPlanetsUseCase = DefaultGetAllPlanetsUseCase(
            planetRepository: repository
        )

        let planets = try await useCase.execute()

        #expect(repository.receivedForceRefreshValues == [false])
        #expect(planets.map(\.name) == ["Tatooine"])
    }

    @MainActor
    @Test("View model refresh force fetches and keeps current planets on failure")
    func viewModelRefreshForceFetchesAndPreservesCurrentState() async {
        let refreshedPlanets = [makePlanet(name: "Hoth")]
        let useCase = GetAllPlanetsUseCaseSpy(plannedResults: [
            .success(refreshedPlanets),
            .failure(.stubbed)
        ])
        let viewModel = ViewModel(
            getAllPlanetsUseCase: useCase,
            shouldGateFirstLaunchForInternet: true
        )

        await viewModel.refreshPlanets()
        await viewModel.refreshPlanets()

        #expect(useCase.receivedForceRefreshValues == [true, true])
        #expect(viewModel.planets == refreshedPlanets)
    }
}

@MainActor
private func makePersistenceService() throws -> PlanetPersistenceService {
    let schema = Schema([PersistentPlanet.self])
    let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
    let container = try ModelContainer(for: schema, configurations: [configuration])
    return PlanetPersistenceService(modelContainer: container)
}

private func makeDTO(name: String) -> PlanetDTO {
    let slug = makeSlug(from: name)

    return PlanetDTO(
        name: name,
        rotationPeriod: "24",
        orbitalPeriod: "364",
        diameter: "10465",
        climate: "temperate",
        gravity: "1 standard",
        terrain: "grasslands",
        surfaceWater: "40",
        population: "200000",
        residents: [],
        films: [],
        created: "2026-03-27T00:00:00.000Z",
        edited: "2026-03-27T00:00:00.000Z",
        url: "https://swapi.dev/api/planets/\(slug)"
    )
}

private func makeRecord(name: String, displayOrder: Int) -> PersistentPlanetRecord {
    makeDTO(name: name).toPersistentRecord(displayOrder: displayOrder)
}

private func makePlanet(name: String) -> Planet {
    makeRecord(name: name, displayOrder: 0).toEntity()
}

private func makeSlug(from name: String) -> String {
    name.lowercased().replacingOccurrences(of: " ", with: "-")
}

private enum TestError: Error {
    case stubbed
}

private nonisolated final class PlanetServiceSpy: PlanetService, @unchecked Sendable {
    private(set) var callCount = 0
    private let response: PlanetsResponse

    init(response: PlanetsResponse) {
        self.response = response
    }

    func getAllPlanets() async throws -> PlanetsResponse {
        callCount += 1
        return response
    }
}

private nonisolated final class PlanetRepositorySpy: PlanetRepository, @unchecked Sendable {
    private(set) var receivedForceRefreshValues: [Bool] = []
    private let planets: [Planet]

    init(planets: [Planet]) {
        self.planets = planets
    }

    func getAllPlanets(forceRefresh: Bool) async throws -> [Planet] {
        receivedForceRefreshValues.append(forceRefresh)
        return planets
    }
}

private nonisolated final class GetAllPlanetsUseCaseSpy: GetAllPlanetsUseCase, @unchecked Sendable {
    private(set) var receivedForceRefreshValues: [Bool] = []
    private var plannedResults: [Result<[Planet], TestError>]

    init(plannedResults: [Result<[Planet], TestError>]) {
        self.plannedResults = plannedResults
    }

    func execute(forceRefresh: Bool) async throws -> [Planet] {
        receivedForceRefreshValues.append(forceRefresh)

        guard !plannedResults.isEmpty else {
            return []
        }

        return try plannedResults.removeFirst().get()
    }
}
