//
//  TimingMiddleware.swift
//  task1_framework
//
//

import Vapor

struct TimingMiddleware: AsyncMiddleware {
    func respond(to request: Vapor.Request, chainingTo next: any Vapor.AsyncResponder) async throws -> Vapor.Response {
        let start = Date()
        
        let response = try await next.respond(to: request)
        
        let elapsed = Date().timeIntervalSince(start)
        
        request.logger.info("⏱️ completed in \(String(format: "%.1f", elapsed)) ms")
        
        return response
    }
    
    
}
