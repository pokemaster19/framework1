import Vapor

// configures your application
public func configure(_ app: Application) async throws {
    // uncomment to serve files from /Public folder
    // app.middleware.use(FileMiddleware(publicDirectory: app.directory.publicDirectory))
    app.middleware = .init()
    app.middleware.use(TimingMiddleware())
    app.middleware.use(LoggingMiddleware())
    app.middleware.use(ErrorHandlingMiddleware())

    app.repository = InMemoryItemRepository()

    // register routes
    try routes(app)
}

// MARK: Repository
extension InMemoryItemRepository: StorageKey {
    typealias Value = InMemoryItemRepository
}

extension Application {
    var repository: InMemoryItemRepository {
        get {
            guard let repository = storage[InMemoryItemRepository.self] else {
                fatalError("Repository not configured. Configure it in configure.swift")
            }
            return repository
        }
        set { storage[InMemoryItemRepository.self] = newValue }
    }
}

// MARK: JsonEncoder
extension Application {
    var encoder: JSONEncoder {
        JSONEncoder()
    }
}
