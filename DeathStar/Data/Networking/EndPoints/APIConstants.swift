//
//  APIConstants.swift
//  DeathStar
//
//  Created by chamara on 2026-03-27.
//
import Foundation

nonisolated enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
}

nonisolated enum ContentType: String {
    case json = "application/json"
    case xwww = "application/x-www-form-urlencoded"
}

nonisolated enum HTTPHeaderField: String {
    case contentType = "Content-Type"
    case authorization = "Authorization"
    case accept = "Accept"
    case origin = "origin"
}
