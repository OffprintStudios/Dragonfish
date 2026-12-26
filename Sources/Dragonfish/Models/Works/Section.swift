import Vapor
import Fluent
import FluentSQL
import SwiftSoup
import struct Foundation.Date

final class Section: Model, @unchecked Sendable {
    static let schema = "sections"

    @ID(custom: FieldKeys.id, generatedBy: .user)
    var id: String?

    @Parent(key: FieldKeys.workID)
    var work: Work

    @Field(key: FieldKeys.title)
    var title: String

    @Field(key: FieldKeys.body)
    var body: String

    @Field(key: FieldKeys.words)
    var words: Int64

    @OptionalField(key: FieldKeys.noteTop)
    var noteTop: String?

    @OptionalField(key: FieldKeys.noteBottom)
    var noteBottom: String?

    @Field(key: FieldKeys.lang)
    var lang: String

    @Field(key: FieldKeys.position)
    var position: Int64

    @Field(key: FieldKeys.isPublic)
    var isPublic: Bool

    @Timestamp(key: FieldKeys.publishedOn, on: .none)
    var publishedOn: Date?

    @Timestamp(key: FieldKeys.createdAt, on: .create)
    var createdAt: Date?

    @Timestamp(key: FieldKeys.updatedAt, on: .update)
    var updatedAt: Date?

    @Timestamp(key: FieldKeys.deletedAt, on: .delete)
    var deletedAt: Date?

    init() { }

    init(id: String? = nil, with formInfo: CreateForm) {
        self.title = formInfo.title
        self.body = formInfo.body
        self.noteTop = formInfo.noteTop
        self.noteBottom = formInfo.noteBottom
    }
}

extension Section {
    struct Create: AsyncMigration {
        func prepare(on database: any Database) async throws {
            try await database.schema(Section.schema)
                .field(FieldKeys.id, .string, .identifier(auto: false))
                .field(FieldKeys.workID, .string, .required, .references(Work.schema, Work.FieldKeys.id, onDelete: .cascade))
                .field(FieldKeys.title, .string, .required)
                .field(FieldKeys.body, .string, .required)
                .field(FieldKeys.words, .int64, .required, .sql(.default(0)))
                .field(FieldKeys.noteTop, .string)
                .field(FieldKeys.noteBottom, .string)
                .field(FieldKeys.lang, .string, .required, .sql(.custom(SQLRaw("DEFAULT 'en'"))))
                .field(FieldKeys.position, .int64, .required)
                .field(FieldKeys.isPublic, .bool, .required, .sql(.default(false)))
                .field(FieldKeys.publishedOn, .datetime)
                .field(FieldKeys.createdAt, .datetime)
                .field(FieldKeys.updatedAt, .datetime)
                .field(FieldKeys.deletedAt, .datetime)
                .create()
        }

        func revert(on database: any Database) async throws {
            try await database.schema(Section.schema).delete()
        }
    }

    struct CreateIndexes: AsyncMigration {
        func prepare(on database: any Database) async throws {
            guard let sql = database as? any SQLDatabase else { 
                fatalError("Database does not support raw SQL execution.")
            }

            try await sql.raw("CREATE INDEX IF NOT EXISTS section_lang_idx ON sections (lang);").run()
            try await sql.raw("CREATE INDEX IF NOT EXISTS section_position_idx ON sections (work_id, position);").run()
            try await sql.raw("CREATE INDEX IF NOT EXISTS section_public_idx ON sections (is_public);").run()
            try await sql.raw("CREATE INDEX IF NOT EXISTS section_published_on_idx ON sections (published_on);").run()
        }

        func revert(on database: any Database) async throws {
            guard let sql = database as? any SQLDatabase else { return }

            try await sql.raw("DROP INDEX IF EXISTS section_lang_idx ON sections;").run()
            try await sql.raw("DROP INDEX IF EXISTS section_position_idx ON sections;").run()
            try await sql.raw("DROP INDEX IF EXISTS section_public_idx ON sections;").run()
            try await sql.raw("DROP INDEX IF EXISTS section_published_on_idx ON sections;").run()
        }
    }

    struct Middleware: AsyncModelMiddleware {
        func create(model section: Section, on db: any Database, next: any AnyAsyncModelResponder) async throws {
            section.title = try SwiftSoup.clean(section.title, .none())!
            section.body = cleanMarkdown(section.body)
            section.words = try countWords(of: try SwiftSoup.clean(section.body, .none())!)

            if let noteTop = section.noteTop {
                section.noteTop = cleanMarkdown(noteTop)
            }

            if let noteBottom = section.noteBottom {
                section.noteBottom = cleanMarkdown(noteBottom)
            }

            let workID = section.$work.id

            // If already inside a transaction, lock directly; otherwise open one.
            if let sql = db as? any SQLDatabase, db.inTransaction {
                try await lockAndAssign(model: section, workID: workID, sql: sql, tx: db)
                return try await next.create(section, on: db)
            }

            return try await db.transaction { tx in
                guard let sql = tx as? any SQLDatabase else {
                    throw Abort(.internalServerError, reason: "SQLDatabase required")
                }
                try await lockAndAssign(model: section, workID: workID, sql: sql, tx: tx)
                return try await next.create(section, on: tx)
            }
        }

        func update(model section: Section, on db: any Database, next: any AnyAsyncModelResponder) async throws {
            section.title = try SwiftSoup.clean(section.title, .none())!
            section.body = cleanMarkdown(section.body)
            section.words = try countWords(of: try SwiftSoup.clean(section.body, .none())!)

            if let noteTop = section.noteTop {
                section.noteTop = cleanMarkdown(noteTop)
            }

            if let noteBottom = section.noteBottom {
                section.noteBottom = cleanMarkdown(noteBottom)
            }

            return try await next.update(section, on: db)
        }

        private func lockAndAssign(model section: Section, workID: String, sql: any SQLDatabase, tx: any Database) async throws {
            try await sql.raw("SELECT pg_advisory_xact_lock(hashtextextended(\(bind: workID), 0))").run()

            let maxOrder = try await Section.query(on: tx)
                .filter(\.$work.$id == workID)
                .sort(\.$position, .descending)
                .first()?
                .position

            section.position = (maxOrder ?? -1) + 1
        }
    }

    struct CreateForm: Content, Validatable {
        var title: String
        var body: String
        var noteTop: String?
        var noteBottom: String?

        static func validations(_ validations: inout Validations) {
            validations.add(
                "title",
                as: String.self,
                is: .count(3...48),
                required: true,
                customFailureDescription: "Section titles should be between 3 and 48 characters long."
            )
            validations.add(
                "body",
                as: String.self,
                is: .count(3...),
                required: true,
                customFailureDescription: "Sections must be at least 3 characters long."
            )
            validations.add(
                "noteTop",
                as: String.self,
                is: .count(3...240),
                required: false,
                customFailureDescription: "Author's notes can only be between 3 and 240 characters long."
            )
            validations.add(
                "noteBottom",
                as: String.self,
                is: .count(3...240),
                required: false,
                customFailureDescription: "Author's notes can only be between 3 and 240 characters long."
            )
        }
    }

    enum FieldKeys {
        static let id: FieldKey = "id"
        static let workID: FieldKey = "work_id"
        static let title: FieldKey = "title"
        static let body: FieldKey = "body"
        static let words: FieldKey = "words"
        static let noteTop: FieldKey = "note_top"
        static let noteBottom: FieldKey = "note_bottom"
        static let lang: FieldKey = "lang"
        static let position: FieldKey = "position"
        static let isPublic: FieldKey = "is_public"
        static let publishedOn: FieldKey = "published_on"
        static let createdAt: FieldKey = "created_at"
        static let updatedAt: FieldKey = "updated_at"
        static let deletedAt: FieldKey = "deleted_at"
    }
}