import Vapor
import Fluent
import FluentSQL
import struct Foundation.Date

final class WorkVote: Model, @unchecked Sendable {
    static let schema = "work_votes"

    @ID(key: .id)
    var id: UUID?

    @Parent(key: FieldKeys.profileID)
    var profile: Profile

    @Parent(key: FieldKeys.workID)
    var work: Work

    @Field(key: FieldKeys.vote)
    var vote: VoteValue

    @Timestamp(key: FieldKeys.createdAt, on: .create)
    var createdAt: Date?

    init() { }

    init(id: UUID? = nil, profileID: String, workID: String, voteValue: VoteValue) {
        self.id = id
        self.$profile.id = profileID
        self.$work.id = workID
        self.vote = vote
    }
}

extension WorkVote {
    struct Create: AsyncMigration {
        func prepare(on database: any Database) async throws {
            try await database.schema(WorkVote.schema)
                .id()
                .field(FieldKeys.profileID, .string, .required, .references(Profile.schema, Profile.FieldKeys.id, onDelete: .cascade))
                .field(FieldKeys.workID, .string, .required, .references(Work.schema, Work.FieldKeys.id, onDelete: .cascade))
                .field(FieldKeys.vote, .int16, .required, .sql(.default(0)))
                .field(FieldKeys.createdAt, .datetime)
                .unique(on: FieldKeys.profileID, FieldKeys.workID)
                .create()

            guard let sql = database as? any SQLDatabase else {
                fatalError("Database does not support raw SQL execution.")
            }

            try await sql.raw("ALTER TABLE work_votes ADD CONSTRAINT work_vote_range_check CHECK (vote IN (-1, 0, 1));").run()
        }

        func revert(on database: any Database) async throws {
            try await database.schema(WorkVote.schema).delete()
        }
    }

    struct CreateTrigger: AsyncMigration {
        func prepare(on database: any Database) async throws {
            guard let sql = database as? any SQLDatabase else {
                fatalError("Database does not support raw SQL execution")
            }

            try await sql.raw("""
                CREATE OR REPLACE FUNCTION update_work_vote_counts()
                RETURNS TRIGGER AS $$
                BEGIN
                    -- 1. Handle a brand new vote (INSERT)
                    IF TG_OP = 'INSERT' THEN
                        IF NEW.vote = 1 THEN
                            UPDATE works SET likes = likes + 1 WHERE id = NEW.work_id;
                        ELSIF NEW.vote = -1 THEN
                            UPDATE works SET dislikes = dislikes + 1 WHERE id = NEW.work_id;
                        END IF;

                    -- 2. Handle a user removing their vote (DELETE)
                    ELSIF TG_OP = 'DELETE' THEN
                        IF OLD.vote = 1 THEN
                            UPDATE works SET likes = likes - 1 WHERE id = OLD.work_id;
                        ELSIF OLD.vote = -1 THEN
                            UPDATE works SET dislikes = dislikes - 1 WHERE id = OLD.work_id;
                        END IF;

                    -- 3. Handle a user changing their vote (UPDATE: e.g., Like to Dislike)
                    ELSIF TG_OP = 'UPDATE' THEN
                        -- If they changed a Like (1) to a Dislike (-1)
                        IF OLD.vote = 1 AND NEW.vote = -1 THEN
                            UPDATE works SET likes = likes - 1, dislikes = dislikes + 1 WHERE id = NEW.work_id;
                        -- If they changed a Dislike (-1) to a Like (1)
                        ELSIF OLD.vote = -1 AND NEW.vote = 1 THEN
                            UPDATE works SET likes = likes + 1, dislikes = dislikes - 1 WHERE id = NEW.work_id;
                        END IF;
                    END IF;

                    RETURN NULL; -- For AFTER triggers, returning NULL is standard
                END;
                $$ LANGUAGE plpgsql;
            """).run()

            try await sql.raw("""
                CREATE TRIGGER trigger_update_work_vote_counts
                AFTER INSERT OR UPDATE OR DELETE ON work_votes
                FOR EACH ROW
                EXECUTE FUNCTION update_work_vote_counts();
            """).run()
        }

        func revert(on database: any Database) async throws {
            guard let sql = database as? any SQLDatabase else { return }

            try await sql.raw("DROP TRIGGER IF EXISTS trigger_update_work_vote_counts ON work_votes;").run()
            try await sql.raw("DROP FUNCTION IF EXISTS update_work_vote_counts();").run()
        }
    }

    enum VoteValue: Int16, Codable {
        case like = 1
        case none = 0
        case dislike = -1
    }

    enum FieldKeys {
        static let id: FieldKey = "id"
        static let profileID: FieldKey = "profile_id"
        static let workID: FieldKey = "work_id"
        static let vote: FieldKey = "vote"
        static let createdAt: FieldKey = "created_at"
    }
}