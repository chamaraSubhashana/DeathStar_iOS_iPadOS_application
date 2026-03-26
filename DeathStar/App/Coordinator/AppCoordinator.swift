//
//  AppCoordinator.swift
//  DeathStar
//
//  Created by chamara on 2026-03-26.
//
import SwiftUI
import Combine

class AppCoordinator: ObservableObject {
    
    @Published var path = NavigationPath()
    private(set) var lastSource: NavigationSource? //Optional: use lastSource if navigation decisions depend on the origin
    
    func setLastSource(_ source: NavigationSource?) {
        lastSource = source
    }

    func navigate(to route: AppRoute, source: NavigationSource = .fromScreen(.none)) {
        lastSource = source
        path.append(route)
    }

    func resetAndGoTo(_ route: AppRoute, source: NavigationSource = .fromScreen(.none)) {
        lastSource = source
        path = NavigationPath()
        path.append(route)
    }

    func goBack() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }

    func resetToRoot() {
        lastSource = nil
        path = NavigationPath()
    }

    func popTo(index: Int) {
        guard index >= 0 else { return }
        guard path.count > index else { return }
        
        let itemsToRemove = path.count - index
        path.removeLast(itemsToRemove)
    }
}
