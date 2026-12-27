import Vapor
import Fluent
import struct Foundation.Date

struct WorkObject: Content {
    var id: String?
    var authorID: String?
    var authorName: String
    var authorAvatar: String
    var title: String
    var blurb: String
    var description: String
    var coverArt: String?
    var bannerArt: String?
    var category: WorkCategory
    var genres: [Work.Genre]
    var rating: ContentRating
    var tags: [TagObject]
    var completionStatus: CompletionStatus
    var kind: WorkKind
    var license: ContentLicense
    var words: Int64
    var views: Int64
    var likes: Int64
    var dislikes: Int64
    var approvalStatus: ApprovalStatus
    var publishedOn: Date?
    var visibility: ContentVisibility
    var lastSectionUpdate: Date?
    var createdAt: Date?
    var updatedAt: Date?

    init(work: Work) throws {
        self.id = try work.requireID()
        self.authorID = work.$author.id
        self.authorName = work.author.username
        self.authorAvatar = work.author.avatar
        self.title = work.title
        self.blurb = work.blurb
        self.description = work.description
        self.coverArt = work.coverArt
        self.bannerArt = work.bannerArt
        self.category = work.category
        self.genres = work.genres
        self.rating = work.rating
        self.tags = try work.tags.map { tag throws in 
            try tag.toObject()
        }
        self.completionStatus = work.completionStatus
        self.kind = work.kind
        self.license = work.license
        self.words = work.words
        self.views = work.views
        self.likes = work.likes
        self.dislikes = work.dislikes
        self.approvalStatus = work.approvalStatus
        self.publishedOn = work.publishedOn
        self.visibility = work.visibility
        self.lastSectionUpdate = work.lastSectionUpdate
        self.createdAt = work.createdAt
        self.updatedAt = work.updatedAt
    }
}