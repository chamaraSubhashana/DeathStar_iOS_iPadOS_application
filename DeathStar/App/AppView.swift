//
//  AppView.swift
//  DeathStar
//
//  Created by chamara on 2026-03-27.
//
import SwiftUI

struct AppView: View {
    
    @StateObject private var coordinator = AppCoordinator()
    @StateObject private var networkMonitor = NetworkMonitor()
    @StateObject private var vm: ViewModel

    init() {
        let getAllPlanetsUseCase: any GetAllPlanetsUseCase = DI.shared.resolve()
        let shouldGateFirstLaunchForInternet = AppConfig.shared.scheme != .mock

        _vm = StateObject(
            wrappedValue: ViewModel(
                getAllPlanetsUseCase: getAllPlanetsUseCase,
                shouldGateFirstLaunchForInternet: shouldGateFirstLaunchForInternet
            )
        )
    }
    
    var body: some View {
        NavigationStack(path: $coordinator.path) {
            SplashScreenView()
                .navigationDestination(for: AppRoute.self) { route in
                    switch route {
                    case .splashScreen:
                        SplashScreenView()
                    case .homeScreen:
                        HomeScreenView()
                    case .none:
                        SplashScreenView()
                    }
                }
        }
        .environmentObject(coordinator)
        .environmentObject(vm)
        .environmentObject(networkMonitor)
        
    }
}
