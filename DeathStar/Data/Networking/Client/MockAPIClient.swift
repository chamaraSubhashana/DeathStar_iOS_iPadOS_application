//
//  MockAPIClient.swift
//  DeathStar
//
//  Created by chamara on 2026-03-27.
//
import Foundation

nonisolated struct MockAPIClient: APIClient {
    func get<T: Decodable>(path: APIEndPoint, responseType: T.Type) async throws -> T {
        switch path {
        case .getAllPlanets:
            return try loadMockResponse(named: "PlanetsResponse", responseType: responseType)
        }
    }

    func post<T: Decodable, U: Encodable>(path: APIEndPoint, body: U, responseType: T.Type) async throws -> T {
        throw unsupportedRequest(method: .post, path: path)
    }

    func put<T: Decodable, U: Encodable>(path: APIEndPoint, body: U, responseType: T.Type) async throws -> T {
        throw unsupportedRequest(method: .put, path: path)
    }

    private func loadMockResponse<T: Decodable>(named fileName: String, responseType: T.Type) throws -> T {
        guard let responseURL = mockResponseURL(named: fileName) else {
            throw APIFailure(message: "Missing mock response file: \(fileName).json", code: nil)
        }

        let data = try Data(contentsOf: responseURL)

        if T.self == Data.self, let rawData = data as? T {
            return rawData
        }

        return try JSONDecoder().decode(T.self, from: data)
    }

    private func mockResponseURL(named fileName: String) -> URL? {
        let bundles = [Bundle.main, Bundle(for: BundleToken.self)]
        let subdirectories = [nil, "Mocks/ApiResponses", "Resources/Mocks/ApiResponses"]

        for bundle in bundles {
            for subdirectory in subdirectories {
                if let url = bundle.url(forResource: fileName, withExtension: "json", subdirectory: subdirectory) {
                    return url
                }
            }
        }

        return nil
    }

    private func unsupportedRequest(method: HTTPMethod, path: APIEndPoint) -> APIFailure {
        APIFailure(message: "Mock client does not support \(method.rawValue) \(path)", code: nil)
    }
}

private final class BundleToken {}
