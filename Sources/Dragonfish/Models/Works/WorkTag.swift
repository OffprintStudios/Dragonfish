import Vapor
import Fluent
import struct Foundation.Date

final class WorkTag: Model, @unchecked Sendable {
    static let schema = "work_tags"

    @ID(key: .id)
    var id: UUID?

    @Parent(key: FieldKeys.workID)
    var work: Work

    @Parent(key: FieldKeys.tagID)
    var tag: Tag

    @Timestamp(key: FieldKeys.createdAt, on: .create)
    var createdAt: Date?

    init() { }
}

extension WorkTag {
    struct Create: AsyncMigration {
        func prepare(on database: any Database) async throws {
            try await database.schema(WorkTag.schema)
                .id()
                .field(FieldKeys.workID, .string, .required, .references(Work.schema, Work.FieldKeys.id, onDelete: .cascade))
                .field(FieldKeys.tagID, .string, .required, .references(Tag.schema, Tag.FieldKeys.id, onDelete: .cascade))
                .field(FieldKeys.createdAt, .datetime)
                .unique(on: FieldKeys.workID, FieldKeys.tagID)
                .create()
        }

        func revert(on database: any Database) async throws {
            try await database.schema(WorkTag.schema).delete()
        }
    }

    enum FieldKeys {
        static let id: FieldKey = "id"
        static let workID: FieldKey = "work_id"
        static let tagID: FieldKey = "tag_id"
        static let createdAt: FieldKey = "created_at"
    }
}