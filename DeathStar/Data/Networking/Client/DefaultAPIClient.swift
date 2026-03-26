//
//  DefaultAPIClient.swift
//  DeathStar
//
//  Created by chamara on 2026-03-27.
//
import Foundation
import Combine

nonisolated final class DefaultAPIClient: APIClient {
    
    private let session: URLSession
    private let jsonEncoder: JSONEncoder
    private let jsonDecoder: JSONDecoder
    private let debugEnabled: Bool
    
    init(
        session: URLSession = {
            let config = URLSessionConfiguration.default
            config.timeoutIntervalForRequest = 100
            config.timeoutIntervalForResource = 180
            return URLSession(configuration: config)
        }(),
        jsonEncoder: JSONEncoder = JSONEncoder(),
        jsonDecoder: JSONDecoder = JSONDecoder()
    ) {
        self.session = session
        self.jsonEncoder = jsonEncoder
        self.jsonDecoder = jsonDecoder
        self.debugEnabled = AppConfig.shared.debugEnabled
    }
    
    func get<T: Decodable>(path: APIEndPoint, responseType: T.Type) async throws -> T {
        var request = URLRequest(url: path.url)
        request.httpMethod = HTTPMethod.get.rawValue
        return try await performRequest(request: &request, responseType: responseType, isPublic: path.isPublic)
    }
    
    func post<T: Decodable, U: Encodable>(path: APIEndPoint, body: U, responseType: T.Type) async throws -> T {
        var request = URLRequest(url: path.url)
        request.httpMethod = HTTPMethod.post.rawValue
        request.httpBody = try jsonEncoder.encode(body)
        return try await performRequest(request: &request, responseType: responseType, isPublic: path.isPublic)
    }
    
    func put<T: Decodable, U: Encodable>(path: APIEndPoint, body: U, responseType: T.Type) async throws -> T {
        var request = URLRequest(url: path.url)
        request.httpMethod = HTTPMethod.put.rawValue
        request.httpBody = try jsonEncoder.encode(body)
        return try await performRequest(request: &request, responseType: responseType, isPublic: path.isPublic)
    }
    
    private func performRequest<T: Decodable>(request: inout URLRequest, responseType: T.Type, isPublic: Bool = false) async throws -> T {
        do {
            // Set default headers
            request.setValue(ContentType.json.rawValue, forHTTPHeaderField: HTTPHeaderField.contentType.rawValue)
            request.setValue(ContentType.json.rawValue, forHTTPHeaderField: HTTPHeaderField.accept.rawValue)
            
            // Handle authentication for non-public endpoints
            if !isPublic {
                
            }
            
            if debugEnabled {
                print("\n Sending \(request.httpMethod ?? "UNKNOWN") request to \(request.url?.absoluteString ?? "unknown URL")")
                print(" Headers: \(request.allHTTPHeaderFields ?? [:])")
                if let body = request.httpBody, let bodyString = String(data: body, encoding: .utf8) {
                    print(" Request body: \(bodyString)")
                }
            }

            // Make the request
            let (data, response) = try await session.data(for: request)
            
            // Process response
            guard let httpResponse = response as? HTTPURLResponse else {
                if debugEnabled { print("Invalid response type") }
                throw URLError(.badServerResponse)
            }
            
            // Get response body for potential logging
            let responseBody = String(data: data, encoding: .utf8) ?? "[Invalid UTF-8]"
            
            // Log response details if debug is enabled
            if debugEnabled {
                print("\n Response (\(httpResponse.statusCode)) from \(request.url?.lastPathComponent ?? "unknown"):")
                print(" Headers: \(httpResponse.allHeaderFields)")
                print(" Response body: \(responseBody)")
            }
            
            // Handle response status code
            switch httpResponse.statusCode {
            case 200..<300:
                do {
                    let decoded: T!
                    if T.self == Data.self {
                        decoded = data as? T
                    } else {
                        decoded = try jsonDecoder.decode(T.self, from: data)
                    }
                    if debugEnabled { print(" Successfully decoded response to \(T.self)") }
                    
                    return decoded
                    
                } catch let decodingError as DecodingError {
                    if debugEnabled { print("Failed to decode response: \(decodingError)") }
                    throw decodingError
                } catch {
                    if debugEnabled { print("Unknown decoding error: \(error)") }
                    throw error
                }
                
            case 401:
                if debugEnabled { print("Unauthorized (401)") }
                throw AuthenticationFailure(message: "Unauthorized request", code: httpResponse.statusCode)
                
            default:
                if let apiError = try? jsonDecoder.decode(APIFailure.self, from: data) {
                    if debugEnabled { print("API Error: \(apiError)") }
                    throw apiError
                }
                
                let errorMessage = "API request failed with status \(httpResponse.statusCode)"
                if debugEnabled {
                    print("\(errorMessage)")
                    print("Response: \(responseBody)")
                }
                throw APIFailure(message: errorMessage, code: httpResponse.statusCode)
            }
        } catch let error as DecodingError {
            if debugEnabled { print("JSON Decoding Error: \(error)") }
            throw error
        } catch let error as URLError {
            if debugEnabled { print("Network Error: \(error.localizedDescription)") }
            throw error
        } catch {
            if debugEnabled { print("Unexpected Error: \(error)") }
            throw error
        }
    }
    
    
}
