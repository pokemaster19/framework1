//
//  ErrorResponse.swift
//  task1_framework
//
//

import Vapor

struct ErrorResponse: Content {
    let code: String
    let message: String
    let requestId: String
}

enum AppError: Error {
    case notFound(id: String)
    case validationFailed(String)
    case internalError

    var code: String {
        switch self {
        case .notFound: "NOT_FOUND"
        case .validationFailed: "VALIDATION_FAILED"
        case .internalError: "INTERNAL_ERROR"
        }
    }

    var message: String {
        switch self {
        case .notFound(let id): "Элемент с id \(id) не найден"
        case .validationFailed(let msg): msg
        case .internalError: "Внутренняя ошибка сервера"
        }
    }

    var status: HTTPStatus {
        switch self {
        case .notFound: .notFound
        case .validationFailed: .badRequest
        case .internalError: .internalServerError
        }
    }
}
