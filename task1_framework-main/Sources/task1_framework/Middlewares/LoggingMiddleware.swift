//
//  LoggingMiddleware.swift
//  task1_framework

//

import Vapor

struct LoggingMiddleware: AsyncMiddleware {
    func respond(to request: Vapor.Request, chainingTo next: any Vapor.AsyncResponder) async throws -> Vapor.Response {
        let requestId = UUID().uuidString
        request.storage[RequestIDKey.self] = requestId
        
        request.headers.replaceOrAdd(name: .xRequestId, value: requestId)
        
        request.logger.info("→ \(request.method) \(request.url.path)")
        
        let response = try await next.respond(to: request)
        
        request.logger.info("← \(response.status)")
        return response
    }
}
