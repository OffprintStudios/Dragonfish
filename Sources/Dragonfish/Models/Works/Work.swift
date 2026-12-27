import Vapor
import Fluent
import FluentSQL
import SwiftSoup
import struct Foundation.Date

final class Work: Model, @unchecked Sendable {
    static let schema = "works"

    @ID(custom: FieldKeys.id, generatedBy: .user)
    var id: String?

    @Parent(key: FieldKeys.authorID)
    var author: Profile

    @OptionalParent(key: FieldKeys.collectionID)
    var collection: Collection?

    @Field(key: FieldKeys.title)
    var title: String

    @Field(key: FieldKeys.blurb)
    var blurb: String

    @Field(key: FieldKeys.description)
    var description: String

    @OptionalField(key: FieldKeys.coverArt)
    var coverArt: String?

    @OptionalField(key: FieldKeys.bannerArt)
    var bannerArt: String?

    @Enum(key: FieldKeys.category)
    var category: WorkCategory

    @Field(key: FieldKeys.genres)
    var genres: [Genre]

    @Enum(key: FieldKeys.rating)
    var rating: ContentRating

    @Siblings(through: WorkTag.self, from: \.$work, to: \.$tag)
    var tags: [Tag]

    @Children(for: \.$work)
    var sections: [Section]

    @Enum(key: FieldKeys.completionStatus)
    var completionStatus: CompletionStatus

    @Enum(key: FieldKeys.kind)
    var kind: WorkKind

    @Enum(key: FieldKeys.license)
    var license: ContentLicense

    @Field(key: FieldKeys.words)
    var words: Int64

    @Field(key: FieldKeys.views)
    var views: Int64

    @Field(key: FieldKeys.likes)
    var likes: Int64

    @Field(key: FieldKeys.dislikes)
    var dislikes: Int64

    @Enum(key: FieldKeys.approvalStatus)
    var approvalStatus: ApprovalStatus

    @Timestamp(key: FieldKeys.publishedOn, on: .none)
    var publishedOn: Date?

    @Enum(key: FieldKeys.visibility)
    var visibility: ContentVisibility

    @Timestamp(key: FieldKeys.lastSectionUpdate, on: .none)
    var lastSectionUpdate: Date?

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
        self.description = formInfo.description
        self.category = formInfo.category
        self.genres = formInfo.genres
        self.rating = formInfo.rating
        self.completionStatus = formInfo.completionStatus
        self.kind = formInfo.kind
        self.license = formInfo.license
    }

    func toObject() throws -> WorkObject {
        return try WorkObject(work: self)
    }
}

extension Work {
    struct Create: AsyncMigration {
        typealias ProfileKeys = Profile.FieldKeys
        typealias WorkKeys = Work.FieldKeys
        typealias CollectionKeys = Collection.FieldKeys

        func prepare(on database: any Database) async throws {
            let categoryType = try await database.enum(WorkCategory.schema).read()
            let ratingType = try await database.enum(ContentRating.schema).read()
            let statusType = try await database.enum(CompletionStatus.schema).read()
            let kindType = try await database.enum(WorkKind.schema).read()
            let licenseType = try await database.enum(ContentLicense.schema).read()
            let approvalStatusType = try await database.enum(ApprovalStatus.schema).read()
            let visibilityType = try await database.enum(ContentVisibility.schema).read()

            try await database.schema(Work.schema)
                .field(WorkKeys.id, .string, .identifier(auto: false))
                .field(WorkKeys.authorID, .string, .required, .references(Profile.schema, ProfileKeys.id, onDelete: .cascade))
                .field(WorkKeys.collectionID, .string, .references(Collection.schema, CollectionKeys.id, onDelete: .cascade))
                .field(WorkKeys.title, .string, .required)
                .field(WorkKeys.blurb, .string, .required)
                .field(WorkKeys.description, .string, .required)
                .field(WorkKeys.coverArt, .string)
                .field(WorkKeys.bannerArt, .string)
                .field(WorkKeys.category, categoryType, .required)
                .field(WorkKeys.genres, .array(of: .string), .required)
                .field(WorkKeys.rating, ratingType, .required)
                .field(WorkKeys.completionStatus, statusType, .required)
                .field(WorkKeys.kind, kindType, .required)
                .field(WorkKeys.license, licenseType, .required)
                .field(WorkKeys.words, .int64, .required, .sql(.default(0)))
                .field(WorkKeys.views, .int64, .required, .sql(.default(0)))
                .field(WorkKeys.likes, .int64, .required, .sql(.default(0)))
                .field(WorkKeys.dislikes, .int64, .required, .sql(.default(0)))
                .field(WorkKeys.approvalStatus, approvalStatusType, .required, .sql(.custom(SQLRaw("DEFAULT 'NotSubmitted'"))))
                .field(WorkKeys.publishedOn, .datetime)
                .field(WorkKeys.visibility, visibilityType, .required, .sql(.custom(SQLRaw("DEFAULT 'Private'"))))
                .field(WorkKeys.lastSectionUpdate, .datetime)
                .field(WorkKeys.createdAt, .datetime)
                .field(WorkKeys.updatedAt, .datetime)
                .field(WorkKeys.deletedAt, .datetime)
                .create()
        }

        func revert(on database: any Database) async throws {
            try await database.schema(Work.schema).delete()
        }
    }

    struct CreateIndexes: AsyncMigration {
        func prepare(on database: any Database) async throws {
            guard let sql = database as? any SQLDatabase else { 
                fatalError("Database does not support raw SQL execution.")
            }

            try await sql.raw("CREATE INDEX IF NOT EXISTS work_title_fts ON works USING GIN ((to_tsvector('english',title)));").run()
            try await sql.raw("CREATE INDEX IF NOT EXISTS work_genres_idx ON works USING GIN (genres);").run()
            try await sql.raw("CREATE INDEX IF NOT EXISTS work_category_idx ON works (\"category\");").run()
            try await sql.raw("CREATE INDEX IF NOT EXISTS work_rating_idx ON works (rating);").run()
            try await sql.raw("CREATE INDEX IF NOT EXISTS work_status_idx ON works (completion_status);").run()
            try await sql.raw("CREATE INDEX IF NOT EXISTS work_kind_idx ON works (kind);").run()
            try await sql.raw("CREATE INDEX IF NOT EXISTS work_published_idx ON works (published_on);").run()
            try await sql.raw("CREATE INDEX IF NOT EXISTS work_last_updated_idx ON works (last_section_update);").run()
            try await sql.raw("CREATE INDEX IF NOT EXISTS work_visibility_idx ON works (visibility);").run()
            try await sql.raw("CREATE INDEX IF NOT EXISTS work_deleted_idx ON works (deleted_at);").run()
        }

        func revert(on database: any Database) async throws {
            guard let sql = database as? any SQLDatabase else { return }

            try await sql.raw("DROP INDEX IF EXISTS work_title_fts ON works;").run()
            try await sql.raw("DROP INDEX IF EXISTS work_genres_idx ON works;").run()
            try await sql.raw("DROP INDEX IF EXISTS work_category_idx ON works;").run()
            try await sql.raw("DROP INDEX IF EXISTS work_rating_idx ON works;").run()
            try await sql.raw("DROP INDEX IF EXISTS work_status_idx ON works;").run()
            try await sql.raw("DROP INDEX IF EXISTS work_kind_idx ON works;").run()
            try await sql.raw("DROP INDEX IF EXISTS work_published_idx ON works;").run()
            try await sql.raw("DROP INDEX IF EXISTS work_last_updated_idx ON works;").run()
            try await sql.raw("DROP INDEX IF EXISTS work_visibility_idx ON works;").run()
            try await sql.raw("DROP INDEX IF EXISTS work_deleted_idx ON works;").run()
        }
    }

    struct Middleware: AsyncModelMiddleware {
        func create(model: Work, on db: any Database, next: any AnyAsyncModelResponder) async throws {
            model.title = try SwiftSoup.clean(model.title, .none())!
            model.blurb = try SwiftSoup.clean(model.blurb, .none())!
            model.description = cleanMarkdown(model.description)

            return try await next.create(model, on: db)
        }

        func update(model: Work, on db: any Database, next: any AnyAsyncModelResponder) async throws {
            model.title = try SwiftSoup.clean(model.title, .none())!
            model.blurb = try SwiftSoup.clean(model.blurb, .none())!
            model.description = cleanMarkdown(model.description)

            return try await next.update(model, on: db)
        }
    }

    func reorderSections(sectionIDs: [String], on db: any Database) async throws {
        try await db.transaction { tx in
            try await self.$sections.load(on: tx)

            let byID = Dictionary(uniqueKeysWithValues: self.sections.compactMap { sec in
                sec.id.map { ($0, sec) }
            })

            for (index, id) in sectionIDs.enumerated() {
                guard let section = byID[id] else { continue }
                section.position = Int64(index)
                try await section.update(on: tx)
            }
        }
    }

    struct CreateForm: Content, Validatable {
        var title: String
        var blurb: String
        var description: String
        var category: WorkCategory
        var genres: [Genre]
        var rating: ContentRating
        var completionStatus: CompletionStatus
        var kind: WorkKind
        var license: ContentLicense

        static func validations(_ validations: inout Validations) {
            validations.add(
                "title",
                as: String.self,
                is: .count(3...48),
                required: true,
                customFailureDescription: "Work titles must be between 3 and 48 characters long."
            )
            validations.add(
                "blurb",
                as: String.self,
                is: .count(3...120),
                required: true,
                customFailureDescription: "Blurbs must be between 3 and 120 characters long."
            )
            validations.add(
                "description",
                as: String.self,
                is: .count(3...),
                required: true,
                customFailureDescription: "Descriptions must be at least 3 characters long."
            )
            validations.add(
                "category",
                as: String.self,
                is: .in(WorkCategory.allCases.map { $0.rawValue })
            )
            let validGenres = Set(Genre.allCases.map { $0.rawValue })
            validations.add(
                "genres",
                as: [String].self,
                is: .custom("must contain 1 to 3 valid genres") { values in 
                    (1...3).contains(values.count) && values.allSatisfy { validGenres.contains($0) }
                }
            )
            validations.add(
                "rating",
                as: String.self,
                is: .in(ContentRating.allCases.map { $0.rawValue })
            )
            validations.add(
                "completionStatus",
                as: String.self,
                is: .in(CompletionStatus.allCases.map { $0.rawValue })
            )
            validations.add(
                "kind",
                as: String.self,
                is: .in(WorkKind.allCases.map { $0.rawValue })
            )
            validations.add(
                "license",
                as: String.self,
                is: .in(ContentLicense.allCases.map { $0.rawValue })
            )
        }
    }

    enum Genre: String, Codable, CaseIterable {
        case actionAdventure = "Action/Adventure"
        case comedy = "Comedy"
        case drama = "Drama"
        case erotica = "Erotica"
        case fantasy = "Fantasy"
        case horror = "Horror"
        case mystery = "Mystery"
        case romance = "Romance"
        case scienceFiction = "Science Fiction"
        case sliceOfLife = "Slice of Life"
        case speculativeFiction = "Speculative Fiction"
        case thriller = "Thriller"
        case tragedy = "Tragedy"
    }

    enum FieldKeys {
        static let id: FieldKey = "id"
        static let authorID: FieldKey = "author_id"
        static let collectionID: FieldKey = "collection_id"
        static let title: FieldKey = "title"
        static let blurb: FieldKey = "blurb"
        static let description: FieldKey = "description"
        static let coverArt: FieldKey = "cover_art"
        static let bannerArt: FieldKey = "banner_art"
        static let category: FieldKey = "category"
        static let genres: FieldKey = "genres"
        static let rating: FieldKey = "rating"
        static let completionStatus: FieldKey = "completion_status"
        static let kind: FieldKey = "kind"
        static let license: FieldKey = "license"
        static let words: FieldKey = "words"
        static let views: FieldKey = "views"
        static let likes: FieldKey = "likes"
        static let dislikes: FieldKey = "dislikes"
        static let approvalStatus: FieldKey = "approval_status"
        static let publishedOn: FieldKey = "published_on"
        static let visibility: FieldKey = "visibility"
        static let lastSectionUpdate: FieldKey = "last_section_update"
        static let createdAt: FieldKey = "created_at"
        static let updatedAt: FieldKey = "updated_at"
        static let deletedAt: FieldKey = "deleted_at"
    }
}