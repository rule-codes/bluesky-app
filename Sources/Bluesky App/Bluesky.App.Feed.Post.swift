public import IETF_RFC_8259
public import ISO_8601

extension Bluesky.App.Feed {
    public struct Post: Sendable, Hashable {
        public let text: String
        public let created: ISO.`8601`.DateTime
        public let languages: [String]
        public let facets: [Bluesky.App.Richtext.Facet]
        public let video: Bluesky.App.Embed.Video?

        public init?(
            text: String,
            created: ISO.`8601`.DateTime,
            languages: [String] = [],
            facets: [Bluesky.App.Richtext.Facet] = [],
            video: Bluesky.App.Embed.Video? = nil
        ) {
            guard text.count <= Self.graphemes, text.utf8.count <= Self.bytes, languages.count <= 3 else { return nil }
            self.text = text
            self.created = created
            self.languages = languages
            self.facets = facets
            self.video = video
        }
    }
}

extension Bluesky.App.Feed.Post {
    public static let collection = "app.bsky.feed.post"

    public static let graphemes = 300

    public static let bytes = 3000

    public var json: IETF.RFC.`8259`.Value {
        var members: [(key: String, value: IETF.RFC.`8259`.Value)] = [
            ("$type", .string(Self.collection)),
            ("text", .string(text)),
            ("createdAt", .string(created.description)),
        ]
        if !languages.isEmpty { members.append(("langs", .array(.init(languages.map { .string($0) })))) }
        if !facets.isEmpty { members.append(("facets", .array(.init(facets.map(\.json))))) }
        if let video { members.append(("embed", video.json)) }
        return .object(.init(members))
    }
}
