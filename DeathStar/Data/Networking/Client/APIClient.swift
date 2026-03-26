//
//  APIClient.swift
//  DeathStar
//
//  Created by chamara on 2026-03-27.
//
import Foundation

nonisolated protocol APIClient: Sendable {
    func get<T: Decodable>(path: APIEndPoint, responseType: T.Type) async throws -> T
    func post<T: Decodable, U: Encodable>(path: APIEndPoint, body: U, responseType: T.Type) async throws -> T
    func put<T: Decodable, U: Encodable>(path: APIEndPoint, body: U, responseType: T.Type) async throws -> T
}
