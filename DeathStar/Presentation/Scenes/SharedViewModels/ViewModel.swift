//
//  ViewModel.swift
//  DeathStar
//
//  Created by chamara on 2026-03-27.
//

import SwiftUI
import Combine

@MainActor
final class ViewModel: ObservableObject {
    
    @Published private(set) var planets: [Planet] = []
    @Published private(set) var splashProgress: Double = 0
    @Published private(set) var isPreparingLaunch = false
    @Published private(set) var isReadyForHome = false
    @Published private(set) var launchOverlayState: LaunchOverlayState?

    let splashBladeColor: Color
    let splashBladeGlowColor: Color
    private let getAllPlanetsUseCase: any GetAllPlanetsUseCase
    private let shouldGateFirstLaunchForInternet: Bool
    private var hasStartedInitialLoad = false

    init(
        getAllPlanetsUseCase: any GetAllPlanetsUseCase,
        shouldGateFirstLaunchForInternet: Bool
    ) {
        self.getAllPlanetsUseCase = getAllPlanetsUseCase
        self.shouldGateFirstLaunchForInternet = shouldGateFirstLaunchForInternet

        if Bool.random() {
            splashBladeColor = Color(red: 0.28, green: 0.72, blue: 1.0)
            splashBladeGlowColor = Color(red: 0.39, green: 0.82, blue: 1.0)
        } else {
            splashBladeColor = Color(red: 1.0, green: 0.27, blue: 0.33)
            splashBladeGlowColor = Color(red: 1.0, green: 0.38, blue: 0.42)
        }
    }

    func prepareLaunchIfNeeded(isConnected: Bool) async {
        guard !hasStartedInitialLoad else { return }
        hasStartedInitialLoad = true
        await runLaunchSequence(isConnected: isConnected)
    }

    func retryLaunch(isConnected: Bool) async {
        guard !isPreparingLaunch else { return }
        await runLaunchSequence(isConnected: isConnected)
    }

    func refreshPlanets() async {
        do {
            planets = try await getAllPlanetsUseCase.execute(forceRefresh: true)
        } catch {
            print("Failed to refresh planets: \(error)")
        }
    }

    private func runLaunchSequence(isConnected: Bool) async {
        isPreparingLaunch = true
        isReadyForHome = false
        launchOverlayState = nil
        splashProgress = 0

        withAnimation(.easeInOut(duration: 1.45)) {
            splashProgress = 0.60
        }
        try? await Task.sleep(nanoseconds: 1_450_000_000)

        do {
            planets = try await getAllPlanetsUseCase.execute()
        } catch {
            if shouldGateFirstLaunchForInternet && planets.isEmpty && (isOfflineError(error) || !isConnected) {
                launchOverlayState = .firstLaunchNeedsInternet
            } else {
                launchOverlayState = .generic(
                    message: "Something went wrong while loading planets. Please try again."
                )
            }
        }

        withAnimation(.easeInOut(duration: 0.28)) {
            splashProgress = 0.75
        }
        try? await Task.sleep(nanoseconds: 1_000_000_000)

        withAnimation(.easeInOut(duration: 0.24)) {
            splashProgress = 1
        }
        try? await Task.sleep(nanoseconds: 240_000_000)

        if launchOverlayState == nil {
            isReadyForHome = true
        }

        isPreparingLaunch = false
    }

    private func isOfflineError(_ error: Error) -> Bool {
        guard let urlError = error as? URLError else { return false }

        switch urlError.code {
        case .notConnectedToInternet,
                .networkConnectionLost,
                .cannotFindHost,
                .cannotConnectToHost,
                .timedOut,
                .internationalRoamingOff,
                .callIsActive,
                .dataNotAllowed:
            return true
        default:
            return false
        }
    }
    
    enum LaunchOverlayState: Equatable {
        case firstLaunchNeedsInternet
        case generic(message: String)

        var title: String {
            switch self {
            case .firstLaunchNeedsInternet:
                return "Need internet for very first time"
            case .generic:
                return "Unable to load planets"
            }
        }

        var message: String {
            switch self {
            case .firstLaunchNeedsInternet:
                return "You only have to connect once, We'll cache the planet archive on this device :)"
            case .generic(let message):
                return message
            }
        }

        var systemImageName: String {
            switch self {
            case .firstLaunchNeedsInternet:
                return "wifi.slash"
            case .generic:
                return "exclamationmark.triangle.fill"
            }
        }
    }
}
