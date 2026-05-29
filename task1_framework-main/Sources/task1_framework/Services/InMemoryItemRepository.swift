//
//  InMemoryItemRepository.swift
//  task1_framework
//
//

import Foundation

actor InMemoryItemRepository: PRItemRepository {
    private var storage: [Item] = []
    
    func getAll() async throws -> [Item] {
        storage
    }
    
    func getById(_ id: UUID) async throws -> Item? {
        storage.first(where: { $0.id == id })
    }
    
    func create(newItem: Item) async {
        storage.append(newItem)
    }
    
    func create(title: String, message: String?, date: Date?) async {
        let newItem = Item(title: title, message: message, date: date)
        storage.append(newItem)
    }
}
