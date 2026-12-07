public import IETF_RFC_8259

extension Bluesky.App.Embed {
    /// The shape of an image or a video as width to height (`app.bsky.embed.defs#aspectRatio`): two whole
    /// numbers of at least 1, in no unit.
    public struct Aspect: Sendable, Hashable {
        public let width: Int
        public let height: Int

        /// The shape `width` to `height`, or nil when either is less than 1.
        public init?(width: Int, height: Int) {
            guard width >= 1, height >= 1 else { return nil }
            self.width = width
            self.height = height
        }
    }
}

extension Bluesky.App.Embed.Aspect {
    /// The shape as the JSON value an embed holds.
    public var json: IETF.RFC.`8259`.Value {
        ["width": .number(.init(width)), "height": .number(.init(height))]
    }
}
