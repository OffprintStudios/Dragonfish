import Vapor
import Fluent
import FluentSQL
import struct Foundation.Date

final class TrendingWork: Model, @unchecked Sendable {
    static let schema = "trending_works"

    @ID(custom: FieldKeys.id, generatedBy: .user)
    var id: String?

    @Field(key: FieldKeys.views)
    var views: Int64

    @Field(key: FieldKeys.netVotes)
    var netVotes: Int64

    @Timestamp(key: FieldKeys.ageInHours, on: .none)
    var ageInHours: Date?

    init() { }
}

extension TrendingWork {
    struct CreateView: AsyncMigration {
        func prepare(on database: any Database) async throws {
            guard let sql = database as? any SQLDatabase else { 
                fatalError("Database does not support raw SQL execution.")
            }

            try await sql.raw("""
                CREATE OR REPLACE VIEW \(unsafeRaw: TrendingWork.schema) AS
                SELECT
                    w.id AS id,
                    w.views,
                    COALESCE(SUM(wv.vote), 0)::BIGINT AS net_votes,
                    EXTRACT(EPOCH FROM (NOW() - w.published_on)) / 3600.0 AS age_in_hours
                FROM works w
                LEFT JOIN work_votes wv ON w.id = wv.work_id
                WHERE w.published_on >= NOW() - INTERVAL '10 days' AND w.published_on <= NOW()
                GROUP BY w.id;
            """).run()
        }

        func revert(on database: any Database) async throws {
            guard let sql = database as? any SQLDatabase else { return }
            try await sql.raw("DROP VIEW IF EXISTS \(unsafeRaw: TrendingWork.schema);").run()
        }
    }

    enum FieldKeys {
        static let id: FieldKey = "id"
        static let views: FieldKey = "views"
        static let netVotes: FieldKey = "net_votes"
        static let ageInHours: FieldKey = "age_in_hours"
    }
}