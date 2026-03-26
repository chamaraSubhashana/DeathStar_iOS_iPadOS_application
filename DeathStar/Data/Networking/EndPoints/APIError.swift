//
//  APIError.swift
//  DeathStar
//
//  Created by chamara on 2026-03-27.
//
import Foundation

nonisolated protocol APIError: Decodable, Encodable, Error, Sendable {}

nonisolated struct APIFailure: APIError, LocalizedError {
    let message: String
    let code: Int?
    var errorDescription: String? { message }
}

nonisolated struct AuthenticationFailure: APIError, LocalizedError {
    let message: String
    let code: Int?
    var errorDescription: String? { message }
}
