public import Bluesky_Atproto
import IETF_RFC_8259

extension Bluesky.App.Video {
    public struct Parts: Sendable, Hashable {
        public let id: String
        public let size: Int
        public let count: Int

        public init(id: String, size: Int, count: Int) {
            self.id = id
            self.size = size
            self.count = count
        }
    }
}

extension Bluesky.App.Video.Parts {
    public init(_ bytes: [UInt8]) throws(Bluesky.Atproto.Unreadable) {
        let members = try Bluesky.Atproto.Members(bytes)
        self.init(id: try members.string("jobId"), size: try members.integer("partSizeBytes"), count: try members.integer("partCount"))
    }

    public func offset(of number: Int) -> Int {
        (number - 1) * size
    }

    public func length(of number: Int, in total: Int) -> Int {
        Swift.max(0, Swift.min(size, total - offset(of: number)))
    }
}
