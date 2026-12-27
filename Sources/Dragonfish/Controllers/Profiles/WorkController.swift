import Vapor
import Fluent
import JWT

struct WorkController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        routes.get("", use: getWorks)

        let secure = routes.grouped(
            Session.Token.authenticator(), 
            Session.Token.guardMiddleware(), 
            IdentityGuard(needs: [.user], checkProfile: true)
        )

        secure.get("all", use: getAllWorks)
        secure.get("new", use: createWork)
        secure.group(":workID") { secureWork in 
            secureWork.get("draft", use: getWork)
            secureWork.patch("update", use: updateWork)
            secureWork.patch("publish", use: publishWork)
            secureWork.delete("delete", use: deleteWork)
        }
    }

    @Sendable
    func getWorks(request: Request) async throws -> Page<WorkObject> {
        let id = request.parameters.get("profileID")!

        return try await Work.query(on: request.db)
            .with(\.$author)
            .with(\.$tags) { nestedQuery in 
                nestedQuery.with(\.$parent)
            }
            .filter(\.$author.$id == id)
            .filter(\.$approvalStatus == .approved)
            .filter(\.$publishedOn != nil)
            .sort(\.$createdAt, .descending)
            .paginate(for: request)
            .map { work throws in 
                try work.toObject()
            }
    }

    @Sendable
    func getAllWorks(request: Request) async throws -> HTTPResponseStatus {
        .ok
    }

    @Sendable
    func createWork(request: Request) async throws -> HTTPResponseStatus {
        .ok
    }

    @Sendable
    func getWork(request: Request) async throws -> HTTPResponseStatus {
        .ok
    }

    @Sendable
    func updateWork(request: Request) async throws -> HTTPResponseStatus {
        .ok
    }

    @Sendable
    func publishWork(request: Request) async throws -> HTTPResponseStatus {
        .ok
    }

    @Sendable
    func deleteWork(request: Request) async throws -> HTTPResponseStatus {
        .ok
    }
}