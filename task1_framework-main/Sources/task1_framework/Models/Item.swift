//
//  Item.swift
//  task1_framework
//
//

import Foundation
import Vapor

struct Item: Equatable, Identifiable, Content {
    var id: UUID = UUID()
    var title: String
    var message: String?
    var date: Date?
}

struct RequestItem: Codable {
    var title: String
    var message: String?
    var date: Date?
}

extension RequestItem: Validatable {
    static func validations(_ validations: inout Vapor.Validations) {
        validations.add("title", as: String.self, is: .custom("title length must be more than 2", validationClosure: { $0.count > 2 }), required: true)
        validations.add("date", as: Date.self, is: .custom("date must be in the future", validationClosure: { $0 >= Date() }), required: false)
    }
}
