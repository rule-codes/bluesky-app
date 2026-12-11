public import IETF_RFC_8259

extension Bluesky.App.Embed {
    public struct Aspect: Sendable, Hashable {
        public let width: Int
        public let height: Int

        public init?(width: Int, height: Int) {
            guard width >= 1, height >= 1 else { return nil }
            self.width = width
            self.height = height
        }
    }
}

extension Bluesky.App.Embed.Aspect {
    public var json: IETF.RFC.`8259`.Value {
        ["width": .number(.init(width)), "height": .number(.init(height))]
    }
}
