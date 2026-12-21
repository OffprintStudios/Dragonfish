import Vapor
import Fluent
import FluentSQL
import SwiftSoup
import struct Foundation.Date

final class Collection: Model, @unchecked Sendable {
    static let schema = "collections"

    @ID(custom: FieldKeys.id, generatedBy: .user)
    var id: String?

    @Parent(key: FieldKeys.authorID)
    var author: Profile

    @Field(key: FieldKeys.title)
    var title: String

    @Field(key: FieldKeys.blurb)
    var blurb: String

    @OptionalField(key: FieldKeys.keyArt)
    var keyArt: String?

    @OptionalField(key: FieldKeys.bannerArt)
    var bannerArt: String?

    @Timestamp(key: FieldKeys.createdAt, on: .create)
    var createdAt: Date?

    @Timestamp(key: FieldKeys.updatedAt, on: .update)
    var updatedAt: Date?

    @Timestamp(key: FieldKeys.deletedAt, on: .delete)
    var deletedAt: Date?

    init() { }

    init(id: String? = nil, with formInfo: CreateForm) {
        self.id = generateID(with: id)
        self.title = formInfo.title
        self.blurb = formInfo.blurb
    }
}

extension Collection {
    struct Create: AsyncMigration {
        func prepare(on database: any Database) async throws {
            try await database.schema(Collection.schema)
                .field(FieldKeys.id, .string, .identifier(auto: false))
                .field(FieldKeys.authorID, .string, .required, .references(Profile.schema, Profile.FieldKeys.id, onDelete: .cascade))
                .field(FieldKeys.title, .string, .required)
                .field(FieldKeys.blurb, .string, .required)
                .field(FieldKeys.keyArt, .string)
                .field(FieldKeys.bannerArt, .string)
                .field(FieldKeys.createdAt, .datetime)
                .field(FieldKeys.updatedAt, .datetime)
                .field(FieldKeys.deletedAt, .datetime)
                .create()
        }

        func revert(on database: any Database) async throws {
            try await database.schema(Collection.schema).delete()
        }
    }

    struct CreateIndexes: AsyncMigration {
        func prepare(on database: any Database) async throws {
            guard let sql = database as? any SQLDatabase else { 
                fatalError("Database does not support raw SQL execution.")
            }

            try await sql.raw("CREATE INDEX IF NOT EXISTS collection_title_fts ON collections USING GIN ((to_tsvector('english',title)));").run()
        }

        func revert(on database: any Database) async throws {
            guard let sql = database as? any SQLDatabase else { return }

            try await sql.raw("DROP INDEX IF EXISTS collection_title_fts ON collections;").run()
        }
    }

    struct Middleware: AsyncModelMiddleware {
        func create(model: Collection, on db: any Database, next: any AnyAsyncModelResponder) async throws {
            model.title = try SwiftSoup.clean(model.title, .none())!
            model.blurb = cleanMarkdown(model.blurb)
            return try await next.create(model, on: db)
        }

        func update(model: Collection, on db: any Database, next: any AnyAsyncModelResponder) async throws {
            model.title = try SwiftSoup.clean(model.title, .none())!
            model.blurb = cleanMarkdown(model.blurb)
            if let keyArt = model.keyArt {
                model.keyArt = try SwiftSoup.clean(keyArt, .none())
            }
            if let bannerArt = model.bannerArt {
                model.bannerArt = try SwiftSoup.clean(bannerArt, .none())
            }
            return try await next.update(model, on: db)
        }
    }

    struct CreateForm: Validatable {
        var title: String
        var blurb: String

        static func validations(_ validations: inout Validations) {
            validations.add(
                "title",
                as: String.self,
                is: .count(3...48),
                required: true,
                customFailureDescription: "Collection titles should be between 3 and 48 characters long."
            )
            validations.add(
                "blurb",
                as: String.self,
                is: .count(3...120),
                required: true,
                customFailureDescription: "Collection blurbs must be between 3 and 120 characters long."
            )
        }
    }

    enum FieldKeys {
        static let id: FieldKey = "id"
        static let authorID: FieldKey = "author_id"
        static let title: FieldKey = "title"
        static let blurb: FieldKey = "blurb"
        static let keyArt: FieldKey = "key_art"
        static let bannerArt: FieldKey = "banner_art"
        static let createdAt: FieldKey = "created_at"
        static let updatedAt: FieldKey = "updated_at"
        static let deletedAt: FieldKey = "deleted_at"
    }
}