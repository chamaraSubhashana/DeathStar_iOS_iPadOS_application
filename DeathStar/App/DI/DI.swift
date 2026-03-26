//
//  DI.swift
//  DeathStar
//
//  Created by chamara on 2026-03-26.
//
import Foundation

final class DI {

    static let shared = DI()
    private let queue = DispatchQueue(label: "com.ezpassport.di", attributes: .concurrent)
    private var services: [String: Any] = [:]
    
    private init() {}
    
    func register<T>(_ type: T.Type, service: T) {
        queue.sync(flags: .barrier) { [weak self] in
            let key = String(describing: type)
            self?.services[key] = service
        }
    }
    
    func resolve<T>() -> T {
        let key = String(describing: T.self)
        
        var service: T?
        queue.sync {
            service = services[key] as? T
        }
        
        guard let resolvedService = service else {
            let errorMessage = "No registered service for type \(T.self)"
            fatalError(errorMessage)
        }
        
        return resolvedService
    }
}
