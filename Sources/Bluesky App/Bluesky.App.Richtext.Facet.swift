public import IETF_RFC_8259

extension Bluesky.App.Richtext {
    /// An annotation of part of a text (`app.bsky.richtext.facet`): the bytes it covers in the text's UTF-8,
    /// from `start` up to and not including `end`, and what that part is. A client shows a link as a link only
    /// when a facet says so.
    public struct Facet: Sendable, Hashable {
        public let start: Int
        public let end: Int
        public let features: [Feature]

        public init(start: Int, end: Int, features: [Feature]) {
            self.start = start
            self.end = end
            self.features = features
        }
    }
}

extension Bluesky.App.Richtext.Facet {
    /// The facet as the JSON value a record holds.
    public var json: IETF.RFC.`8259`.Value {
        [
            "index": ["byteStart": .number(.init(start)), "byteEnd": .number(.init(end))],
            "features": .array(.init(features.map(\.json))),
        ]
    }
}
