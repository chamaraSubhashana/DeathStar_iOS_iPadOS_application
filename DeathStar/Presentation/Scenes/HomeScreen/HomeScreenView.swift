//
//  HomeScreenView.swift
//  DeathStar
//
//  Created by chamara on 2026-03-27.
//
import SwiftUI
import UIKit

struct HomeScreenView: View {
    @Environment(\.colorScheme) private var colorScheme
    @EnvironmentObject private var vm: ViewModel
    @EnvironmentObject private var networkMonitor: NetworkMonitor

    @Namespace private var planetAnimation
    @FocusState private var isSearchFocused: Bool

    @State private var searchText = ""
    @State private var selectedSort: PlanetSortOption = .none
    @State private var selectedPlanet: Planet?
    @State private var isShowingAbout = false

    private var isPad: Bool {
        UIDevice.current.userInterfaceIdiom == .pad
    }

    private var filteredAndSortedPlanets: [Planet] {
        let filteredPlanets: [Planet]
        if searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            filteredPlanets = vm.planets
        } else {
            filteredPlanets = vm.planets.filter {
                $0.name.localizedCaseInsensitiveContains(searchText)
            }
        }

        guard selectedSort != .none else { return filteredPlanets }

        return filteredPlanets.sorted { lhs, rhs in
            let leftValue = numericValue(for: lhs, sort: selectedSort)
            let rightValue = numericValue(for: rhs, sort: selectedSort)

            switch (leftValue, rightValue) {
            case let (left?, right?):
                if left == right {
                    return lhs.name < rhs.name
                }
                return left > right
            case (.some, nil):
                return true
            case (nil, .some):
                return false
            case (nil, nil):
                return lhs.name < rhs.name
            }
        }
    }

    private var backgroundColor: Color {
        colorScheme == .dark ? .black : .white
    }

    private var foregroundColor: Color {
        colorScheme == .dark ? .white : .black
    }

    private var cardBackgroundColor: Color {
        colorScheme == .dark ? Color.white.opacity(0.06) : Color.black.opacity(0.04)
    }

    private var gridColumns: [GridItem] {
        [GridItem(.adaptive(minimum: 320, maximum: 420), spacing: 20)]
    }

    var body: some View {
        ZStack {
            backgroundColor
                .ignoresSafeArea()

            VStack(spacing: 0) {
                header

                ScrollView {
                    if filteredAndSortedPlanets.isEmpty {
                        emptyState
                            .padding(.top, 90)
                    } else if isPad {
                        LazyVGrid(columns: gridColumns, spacing: 20) {
                            planetCards
                        }
                        .padding(.horizontal, 28)
                        .padding(.top, 20)
                        .padding(.bottom, 120)
                    } else {
                        LazyVStack(spacing: 16) {
                            planetCards
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                        .padding(.bottom, 120)
                    }
                }
                .scrollIndicators(.hidden)
                .scrollDisabled(selectedPlanet != nil)
                .refreshable {
                    await vm.refreshPlanets()
                }
            }
            .allowsHitTesting(selectedPlanet == nil)

            if let selectedPlanet {
                PlanetDetailOverlay(
                    planet: selectedPlanet,
                    namespace: planetAnimation,
                    isConnected: networkMonitor.isConnected
                ) {
                    withAnimation(.spring(response: 0.45, dampingFraction: 0.86)) {
                        self.selectedPlanet = nil
                    }
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .safeAreaInset(edge: .bottom) {
            if selectedPlanet == nil {
                searchBar
                    .padding(.horizontal, isPad ? 28 : 20)
                    .padding(.top, 8)
                    .padding(.bottom, 12)
                    .background(backgroundColor.opacity(0.001))
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.easeInOut(duration: 0.2), value: selectedPlanet == nil)
        .fullScreenCover(isPresented: $isShowingAbout) {
            AboutBottomSheet {
                isShowingAbout = false
            }
        }
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Planets")
                    .font(.system(size: isPad ? 34 : 30, weight: .bold, design: .rounded))
                    .foregroundStyle(foregroundColor)
                    .accessibilityIdentifier("home.title")

                Text("\(filteredAndSortedPlanets.count) planets")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundStyle(foregroundColor.opacity(0.58))
            }

            Spacer()

            Menu {
                Section("Sort By") {
                    ForEach(PlanetSortOption.allCases) { option in
                        Button {
                            selectedSort = option
                        } label: {
                            if selectedSort == option {
                                Label(option.title, systemImage: "checkmark")
                            } else {
                                Text(option.title)
                            }
                        }
                    }
                }

                Divider()

                Button("About") {
                    isShowingAbout = true
                }
            } label: {
                Image(systemName: "line.3.horizontal")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(foregroundColor)
                    .frame(width: 46, height: 46)
                    .background(.ultraThinMaterial, in: Circle())
                    .overlay {
                        Circle()
                            .stroke(foregroundColor.opacity(0.08), lineWidth: 1)
                    }
            }
        }
        .padding(.horizontal, isPad ? 28 : 20)
        .padding(.top, 18)
        .padding(.bottom, 8)
    }

    @ViewBuilder
    private var planetCards: some View {
        ForEach(filteredAndSortedPlanets) { planet in
            Button {
                isSearchFocused = false

                withAnimation(.spring(response: 0.45, dampingFraction: 0.86)) {
                    selectedPlanet = planet
                }
            } label: {
                HStack(spacing: 16) {
                    PlanetArtworkView(
                        planet: planet,
                        isConnected: networkMonitor.isConnected,
                        size: 72
                    )
                    .matchedGeometryEffect(id: "image-\(planet.id)", in: planetAnimation)

                    VStack(alignment: .leading, spacing: 6) {
                        Text(planet.name)
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundStyle(foregroundColor)
                            .matchedGeometryEffect(id: "name-\(planet.id)", in: planetAnimation)

                        Text(planet.climate)
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundStyle(foregroundColor.opacity(0.62))
                            .multilineTextAlignment(.leading)
                    }

                    Spacer(minLength: 0)
                }
                .padding(18)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(cardBackgroundColor, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .stroke(foregroundColor.opacity(colorScheme == .dark ? 0.08 : 0.05), lineWidth: 1)
                }
            }
            .buttonStyle(.plain)
            .opacity(selectedPlanet?.id == planet.id ? 0.001 : 1)
        }
    }

    private var searchBar: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(foregroundColor.opacity(0.55))

            TextField("Search planets", text: $searchText)
                .focused($isSearchFocused)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .foregroundStyle(foregroundColor)
                .accessibilityIdentifier("home.searchField")

            if !searchText.isEmpty {
                Button {
                    searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(foregroundColor.opacity(0.4))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .background(.ultraThinMaterial, in: Capsule())
        .overlay {
            Capsule()
                .stroke(foregroundColor.opacity(colorScheme == .dark ? 0.12 : 0.08), lineWidth: 1)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 14) {
            Image(systemName: "magnifyingglass.circle")
                .font(.system(size: 44))
                .foregroundStyle(foregroundColor.opacity(0.4))

            Text("No planets found")
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundStyle(foregroundColor)

            Text("Try a different search phrase.")
                .font(.system(size: 15, weight: .medium, design: .rounded))
                .foregroundStyle(foregroundColor.opacity(0.55))
        }
        .padding(.horizontal, 24)
    }

    private func numericValue(for planet: Planet, sort: PlanetSortOption) -> Int64? {
        let source: String

        switch sort {
        case .none:
            return nil
        case .rotationPeriod:
            source = planet.rotationPeriod
        case .orbitalPeriod:
            source = planet.orbitalPeriod
        case .diameter:
            source = planet.diameter
        case .population:
            source = planet.population
        }

        let digits = source.filter(\.isNumber)
        guard !digits.isEmpty else { return nil }
        return Int64(digits)
    }
}

private enum PlanetSortOption: String, CaseIterable, Identifiable {
    case none
    case rotationPeriod
    case orbitalPeriod
    case diameter
    case population

    var id: String { rawValue }

    var title: String {
        switch self {
        case .none:
            return "Off"
        case .rotationPeriod:
            return "Rotation Period"
        case .orbitalPeriod:
            return "Orbital Period"
        case .diameter:
            return "Diameter"
        case .population:
            return "Population"
        }
    }
}

private struct PlanetArtworkView: View {
    let isConnected: Bool
    let size: CGFloat
    private let imageURL: URL?

    @State private var loadedImage: UIImage?
    @State private var isLoading = false
    @State private var didFailToLoad = false

    init(planet: Planet, isConnected: Bool, size: CGFloat) {
        self.isConnected = isConnected
        self.size = size
        self.imageURL = planet.imageURL
        _loadedImage = State(initialValue: planet.imageURL.flatMap { PlanetImageCache.shared.image(for: $0) })
    }

    var body: some View {
        Group {
            if let loadedImage {
                Image(uiImage: loadedImage)
                    .resizable()
                    .scaledToFill()
            } else if isConnected, imageURL != nil, !didFailToLoad {
                ProgressView()
                    .tint(.secondary)
            } else {
                fallbackImage
            }
        }
        .frame(width: size, height: size)
        .background(Color.white.opacity(0.06), in: Circle())
        .clipShape(Circle())
        .overlay {
            Circle()
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        }
        .task(id: imageURL) {
            await loadImageIfNeeded()
        }
    }

    private var fallbackImage: some View {
        Image("deathStar")
            .resizable()
            .scaledToFit()
            .padding(size * 0.18)
    }

    private func loadImageIfNeeded() async {
        guard isConnected, let imageURL, loadedImage == nil, !isLoading else { return }

        if let cachedImage = PlanetImageCache.shared.image(for: imageURL) {
            loadedImage = cachedImage
            return
        }

        didFailToLoad = false
        isLoading = true
        defer { isLoading = false }

        do {
            let (data, _) = try await URLSession.shared.data(from: imageURL)

            guard let image = UIImage(data: data) else { return }

            PlanetImageCache.shared.store(image, for: imageURL)
            loadedImage = image
        } catch {
            didFailToLoad = true
        }
    }
}

private final class PlanetImageCache {
    static let shared = PlanetImageCache()

    private let cache = NSCache<NSURL, UIImage>()

    private init() {}

    func image(for url: URL) -> UIImage? {
        cache.object(forKey: url as NSURL)
    }

    func store(_ image: UIImage, for url: URL) {
        cache.setObject(image, forKey: url as NSURL)
    }
}

private struct PlanetDetailOverlay: View {
    @Environment(\.colorScheme) private var colorScheme

    let planet: Planet
    let namespace: Namespace.ID
    let isConnected: Bool
    let onClose: () -> Void

    private var backgroundColor: Color {
        colorScheme == .dark ? .black : .white
    }

    private var foregroundColor: Color {
        colorScheme == .dark ? .white : .black
    }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            backgroundColor
                .opacity(0.97)
                .ignoresSafeArea()
                .onTapGesture(perform: onClose)

            ScrollView {
                VStack(spacing: 22) {
                    PlanetArtworkView(
                        planet: planet,
                        isConnected: isConnected,
                        size: 154
                    )
                    .matchedGeometryEffect(id: "image-\(planet.id)", in: namespace)
                    .padding(.top, 80)

                    Text(planet.name)
                        .font(.system(size: 30, weight: .bold, design: .rounded))
                        .foregroundStyle(foregroundColor)
                        .multilineTextAlignment(.center)
                        .matchedGeometryEffect(id: "name-\(planet.id)", in: namespace)

                    VStack(spacing: 14) {
                        PlanetDetailRow(title: "Orbital Period", value: planet.orbitalPeriod)
                        PlanetDetailRow(title: "Gravity", value: planet.gravity)
                    }
                    .padding(20)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                            .stroke(foregroundColor.opacity(colorScheme == .dark ? 0.08 : 0.05), lineWidth: 1)
                    }
                    .padding(.horizontal, 20)

                    Spacer(minLength: 40)
                }
                .padding(.bottom, 40)
            }

            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(foregroundColor)
                    .frame(width: 46, height: 46)
                    .background(.ultraThinMaterial, in: Circle())
                    .overlay {
                        Circle()
                            .stroke(foregroundColor.opacity(0.08), lineWidth: 1)
                    }
            }
            .padding(.top, 18)
            .padding(.trailing, 20)
        }
        .transition(.opacity)
    }
}

private struct PlanetDetailRow: View {
    let title: String
    let value: String

    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundStyle(.primary)

            Spacer()

            Text(value)
                .font(.system(size: 15, weight: .medium, design: .rounded))
                .foregroundStyle(.secondary)
        }
    }
}

private struct AboutBottomSheet: View {
    @Environment(\.colorScheme) private var colorScheme

    let onClose: () -> Void

    private var backgroundColor: Color {
        colorScheme == .dark ? .black : .white
    }

    private var foregroundColor: Color {
        colorScheme == .dark ? .white : .black
    }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            backgroundColor
                .ignoresSafeArea()

            VStack(spacing: 20) {
                Spacer()

                Text("Applicant")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundStyle(foregroundColor)

                Image("me")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 180, height: 180)
                    .clipShape(Circle())
                    .overlay {
                        Circle()
                            .stroke(foregroundColor.opacity(0.1), lineWidth: 1)
                    }

                Text("Chamara Silva")
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundStyle(foregroundColor)

                Link("https://www.linkedin.com/in/chamara-silva-809742217", destination: URL(string: "https://www.linkedin.com/in/chamara-silva-809742217")!)
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundStyle(.blue)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)

                Spacer()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.horizontal, 24)

            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(foregroundColor)
                    .frame(width: 46, height: 46)
                    .background(.ultraThinMaterial, in: Circle())
                    .overlay {
                        Circle()
                            .stroke(foregroundColor.opacity(0.08), lineWidth: 1)
                    }
            }
            .padding(.top, 18)
            .padding(.trailing, 20)
        }
    }
}

private extension Planet {
    var imageURL: URL? {
        let seed = name
            .lowercased()
            .replacingOccurrences(of: " ", with: "-")
            .replacingOccurrences(of: "/", with: "-")

        return URL(string: "https://picsum.photos/seed/\(seed)/300/300")
    }
}
