//
//  RegisterDI.swift
//  DeathStar
//
//  Created by chamara on 2026-03-26.
//
import Foundation
import SwiftData

final class RegisterDI {
    @MainActor static func register() {
        let isMocked: Bool = AppConfig.shared.scheme == AppScheme.mock
        
        let apiClient: any APIClient
        if isMocked {
            apiClient = MockAPIClient()
        } else {
            apiClient = DefaultAPIClient()
        }

        let planetService: any PlanetService = PlanetServiceImpl(apiClient: apiClient)
        let modelContainer = makeModelContainer()
        let persistenceService = PlanetPersistenceService(modelContainer: modelContainer)
        let planetRepository: any PlanetRepository = PlanetRepositoryImpl(
            planetService: planetService,
            persistenceService: persistenceService
        )
        let getAllPlanetsUseCase: any GetAllPlanetsUseCase = DefaultGetAllPlanetsUseCase(
            planetRepository: planetRepository
        )

        DI.shared.register((any GetAllPlanetsUseCase).self, service: getAllPlanetsUseCase)
    }

    @MainActor
    private static func makeModelContainer() -> ModelContainer {
        let schema = Schema([
            PersistentPlanet.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }
}
