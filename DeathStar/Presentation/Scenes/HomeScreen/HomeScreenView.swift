//
//  HomeScreenView.swift
//  DeathStar
//
//  Created by chamara on 2026-03-27.
//
import SwiftUI

struct HomeScreenView: View {
    @Environment(\.colorScheme) private var colorScheme
    @EnvironmentObject private var vm: ViewModel

    var body: some View {
        ZStack {
            (colorScheme == .dark ? Color.black : Color.white)
                .ignoresSafeArea()

            VStack(spacing: 12) {
                Text("Home Screen")
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                Text("\(vm.planets.count) planets loaded")
                    .font(.system(size: 15, weight: .medium, design: .rounded))
                    .foregroundStyle(.secondary)
            }
            .foregroundStyle(colorScheme == .dark ? .white : .black)
            .padding(24)
        }
        .toolbar(.hidden, for: .navigationBar)
    }
}
