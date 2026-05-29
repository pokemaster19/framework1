//
//  ErrorHandlingMiddleware.swift
//  task1_framework
//
//

import Vapor

struct ErrorHandlingMiddleware: AsyncMiddleware {
    func respond(to request: Vapor.Request, chainingTo next: any Vapor.AsyncResponder) async throws -> Vapor.Response {
        do {
            return try await next.respond(to: request)
        } catch {
            let requestId = request.storage[RequestIDKey.self] ?? UUID().uuidString
            
            let (status, errorResponse) = makeErrorResponse(error, requestId: requestId)
            request.logger.error("❌ \(error)")
            
            let response = Response(status: status)
            try response.content.encode(errorResponse, as: .json)
            return response
        }
    }
    
    private func makeErrorResponse(_ error: any Error, requestId: String) -> (HTTPStatus, ErrorResponse) {
        if let abort = error as? Abort {
            let code: String
            switch abort.status {
            case .notFound:          code = "NOT_FOUND"
            case .badRequest:        code = "BAD_REQUEST"
            case .unauthorized:      code = "UNAUTHORIZED"
            case .forbidden:         code = "FORBIDDEN"
            case .internalServerError: code = "INTERNAL_ERROR"
            default:                 code = "ABORT_\(abort.status.code)"
            }
            
            return (abort.status, ErrorResponse(
                code: code,
                message: abort.reason,
                requestId: requestId
            ))
        }
        
        if let validationError = error as? ValidationsError {
            return (.badRequest, ErrorResponse(
                code: "VALIDATION_FAILED",
                message: validationError.reason,
                requestId: requestId
            ))
        }
        
        if let appError = error as? AppError {
            return (appError.status, ErrorResponse(
                code: appError.code,
                message: appError.message,
                requestId: requestId
            ))
        }
        
        return (.internalServerError, ErrorResponse(
            code: "INTERNAL_ERROR",
            message: "Внутренняя ошибка сервера",
            requestId: requestId
        ))
    }
}
