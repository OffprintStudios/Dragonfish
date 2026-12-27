import Vapor
import Fluent
import struct Foundation.Date

struct TagObject: Content {
    var id: String?
    var name: String
    var description: String?
    var parent: TagParentObject?
    var kind: Tag.TagKind
    var createdAt: Date?

    init(tag: Tag) throws {
        self.id = try tag.requireID()
        self.name = tag.name
        self.description = tag.description
        if let parentTag = tag.$parent.value.flatMap({ $0 }) {
            self.parent = try TagParentObject(tag: parentTag)
        } else {
            self.parent = nil
        }
        self.kind = tag.kind
        self.createdAt = tag.createdAt
    }
}

struct TagParentObject: Content {
    var id: String?
    var name: String
    var description: String?
    var kind: Tag.TagKind
    var createdAt: Date?

    init(tag: Tag) throws {
        self.id = try tag.requireID()
        self.name = tag.name
        self.description = tag.description
        self.kind = tag.kind
        self.createdAt = tag.createdAt
    }
}