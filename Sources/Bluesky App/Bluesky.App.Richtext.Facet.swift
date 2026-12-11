public import IETF_RFC_8259

extension Bluesky.App.Richtext {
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
    public var json: IETF.RFC.`8259`.Value {
        [
            "index": ["byteStart": .number(.init(start)), "byteEnd": .number(.init(end))],
            "features": .array(.init(features.map(\.json))),
        ]
    }
}
