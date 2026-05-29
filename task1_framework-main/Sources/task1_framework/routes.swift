import Vapor
import VaporToOpenAPI

func routes(_ app: Application) throws {
    app.get("Swagger", "swagger.json") { req in
        req.application.routes.openAPI(
            info: InfoObject(
                title: "Example API",
                description: "Example API description",
                version: "0.1.0",
            )
        )
    }
    .excludeFromOpenAPI()
    
    app.get("swagger") { req -> Response in
        let html = """
        <!DOCTYPE html>
        <html lang="en">
        <head>
          <meta charset="UTF-8">
          <title>Swagger UI</title>
          <link rel="stylesheet" type="text/css" href="https://cdn.jsdelivr.net/npm/swagger-ui-dist/swagger-ui.css" >
        </head>
        <body>
          <div id="swagger-ui"></div>
          <script src="https://cdn.jsdelivr.net/npm/swagger-ui-dist/swagger-ui-bundle.js"></script>
          <script>
            const ui = SwaggerUIBundle({
              url: "/Swagger/swagger.json",
              dom_id: '#swagger-ui',
              presets: [
                SwaggerUIBundle.presets.apis,
                SwaggerUIBundle.SwaggerUIStandalonePreset
              ],
              layout: "BaseLayout"
            })
          </script>
        </body>
        </html>
        """
        return Response(status: .ok, headers: ["Content-Type": "text/html"], body: .init(string: html))
    }
    .excludeFromOpenAPI()
    
    app.get("api", "items") { req async throws -> [Item] in
        try await req.application.repository.getAll()
    }
    .openAPI(
        summary: "Gets all items."
    )
    .response(
        body: .type([Item].self)
    )
    
    app.get("api", "items", ":id") { req async throws -> Item in
        guard let id = UUID(req.parameters.get("id")!),
              let responce = try await req.application.repository.getById(id)
        else {
            throw Abort(.badRequest)
        }
        return responce
    }
    .openAPI(
        summary: "Gets item by id."
    )
    .response(
        body: .type(Item.self)
    )
    
    app.post("api", "items") { req async throws -> Item in
        try RequestItem.validate(content: req)
        
        let item = try req.content.decode(RequestItem.self)
        let newItem = Item(title: item.title, message: item.message, date: item.date)
        await req.application.repository.create(newItem: newItem)
        return newItem
    }
    .openAPI(
        summary: "Create Item.",
        description: "Creates a new item and stores it in the repository.",
        body: .type(RequestItem.self)
    )
    .response(
        body: .type(Item.self)
    )
}

