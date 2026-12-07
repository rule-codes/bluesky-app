public import IETF_RFC_8259
public import ISO_8601

extension Bluesky.App.Feed {
    /// A post (`app.bsky.feed.post`): its text, the moment its author says it was made, the languages of the
    /// text, the facets that annotate the text, and a video when it carries one.
    public struct Post: Sendable, Hashable {
        public let text: String
        public let created: ISO.`8601`.DateTime
        public let languages: [String]
        public let facets: [Bluesky.App.Richtext.Facet]
        public let video: Bluesky.App.Embed.Video?

        /// The post, or nil when the text is longer than the lexicon allows or more than 3 languages are named.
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
    /// The collection a post is a record of.
    public static let collection = "app.bsky.feed.post"

    /// The most graphemes the lexicon allows a post's text.
    public static let graphemes = 300

    /// The most UTF-8 bytes the lexicon allows a post's text.
    public static let bytes = 3000

    /// The post as the JSON value of its record.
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
