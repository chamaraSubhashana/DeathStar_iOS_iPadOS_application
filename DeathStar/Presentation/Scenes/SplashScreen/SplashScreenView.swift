//
//  SplashScreenView.swift
//  DeathStar
//
//  Created by chamara on 2026-03-27.
//
import SwiftUI

struct SplashScreenView: View {
    @Environment(\.colorScheme) private var colorScheme
    @EnvironmentObject private var coordinator: AppCoordinator
    @EnvironmentObject private var vm: ViewModel
    @EnvironmentObject private var networkMonitor: NetworkMonitor
    @State private var isDeathStarBreathing = false

    var body: some View {
        ZStack {
            backgroundColor
                .ignoresSafeArea()

            VStack(spacing: 28) {
                Text("DEATH STAR")
                    .font(.system(size: 28, weight: .black, design: .rounded))
                    .tracking(7)
                    .foregroundStyle(foregroundColor)
                
                Image("deathStar")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 70, height: 70)
                    .scaleEffect(isDeathStarBreathing ? 1.08 : 0.94)
                    .opacity(isDeathStarBreathing ? 1 : 0.78)

                LightsaberProgressBar(
                    progress: vm.splashProgress,
                    bladeColor: vm.splashBladeColor,
                    bladeGlowColor: vm.splashBladeGlowColor
                )
                .frame(maxWidth: 320)
                .padding(.top, 6)
                
                Text("Loading planets")
                    .font(.system(size: 12, weight: .medium, design: .monospaced))
                    .tracking(2)
                    .textCase(.uppercase)
                    .foregroundStyle(foregroundColor.opacity(0.64))
            }
            .padding(.horizontal, 32)

            if let overlayState = vm.launchOverlayState {
                SplashLaunchOverlay(
                    state: overlayState,
                    isConnected: networkMonitor.isConnected
                ) {
                    Task {
                        await vm.retryLaunch(isConnected: networkMonitor.isConnected)
                    }
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .task {
            await vm.prepareLaunchIfNeeded(isConnected: networkMonitor.isConnected)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.55).repeatForever(autoreverses: true)) {
                isDeathStarBreathing = true
            }
        }
        .onChange(of: vm.isReadyForHome) { _, isReadyForHome in
            guard isReadyForHome else { return }
            coordinator.resetAndGoTo(.homeScreen)
        }
        .onChange(of: networkMonitor.isConnected) { _, isConnected in
            guard isConnected, vm.launchOverlayState == .firstLaunchNeedsInternet else { return }
            Task {
                await vm.retryLaunch(isConnected: isConnected)
            }
        }
    }

    private var backgroundColor: Color {
        colorScheme == .dark ? .black : .white
    }

    private var foregroundColor: Color {
        colorScheme == .dark ? .white : .black
    }
}

private struct LightsaberProgressBar: View {
    @Environment(\.colorScheme) private var colorScheme

    let progress: Double
    let bladeColor: Color
    let bladeGlowColor: Color

    @State private var isGlowing = false

    var body: some View {
        HStack(spacing: -14) {
            Image("lightsaber")
                .resizable()
                .scaledToFill()
                .frame(width: 96, height: 42)
                .clipped()

            GeometryReader { proxy in
                let clampedProgress = min(max(progress, 0), 1)
                let bladeWidth = max(12, proxy.size.width * clampedProgress)

                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(trackColor)
                        .frame(height: 12)

                    Capsule()
                        .fill(bladeGlowColor.opacity(isGlowing ? 0.72 : 0.54))
                        .frame(width: bladeWidth, height: 8)
                        .blur(radius: isGlowing ? 12 : 8)
                        .shadow(color: bladeGlowColor.opacity(0.82), radius: isGlowing ? 22 : 14)

                    Capsule()
                        .fill(bladeColor)
                        .frame(width: bladeWidth, height: 4)
                }
                .frame(height: 28)
            }
        }
        .frame(height: 28)
        .offset(x: -8)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.05).repeatForever(autoreverses: true)) {
                isGlowing = true
            }
        }
    }

    private var trackColor: Color {
        colorScheme == .dark
        ? Color.white.opacity(0.12)
        : Color.black.opacity(0.08)
    }
}

private struct SplashLaunchOverlay: View {
    @Environment(\.colorScheme) private var colorScheme

    let state: ViewModel.LaunchOverlayState
    let isConnected: Bool
    let retryAction: () -> Void

    var body: some View {
        ZStack {
            backgroundColor
                .opacity(0.97)
                .ignoresSafeArea()

            VStack(spacing: 20) {
                Image(systemName: state.systemImageName)
                    .font(.system(size: 40, weight: .semibold))
                    .foregroundStyle(iconColor)

                VStack(spacing: 10) {
                    Text(state.title)
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(foregroundColor)

                    Text(state.message)
                        .font(.system(size: 15, weight: .medium, design: .rounded))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(foregroundColor.opacity(0.68))
                        .lineSpacing(4)
                }

                Button(action: retryAction) {
                    Text(isConnected ? "Continue" : "Try Again")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .padding(.horizontal, 22)
                        .padding(.vertical, 12)
                        .background(
                            Capsule()
                                .fill(foregroundColor.opacity(colorScheme == .dark ? 0.12 : 0.08))
                        )
                }
                .buttonStyle(.plain)
                .foregroundStyle(foregroundColor)
                .disabled(!isConnected && state == .firstLaunchNeedsInternet)
                .opacity(!isConnected && state == .firstLaunchNeedsInternet ? 0.45 : 1)
            }
            .padding(.horizontal, 34)
        }
        .transition(.opacity)
    }

    private var backgroundColor: Color {
        colorScheme == .dark ? .black : .white
    }

    private var foregroundColor: Color {
        colorScheme == .dark ? .white : .black
    }

    private var iconColor: Color {
        switch state {
        case .firstLaunchNeedsInternet:
            return .orange
        case .generic:
            return .red
        }
    }
}
