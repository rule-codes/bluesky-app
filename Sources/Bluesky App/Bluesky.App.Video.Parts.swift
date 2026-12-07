public import Bluesky_Atproto
import IETF_RFC_8259

extension Bluesky.App.Video {
    /// An upload in parts that the video service has opened, the reply of `app.bsky.video.startUpload`: its
    /// job, the size of every part but the last, and how many parts it takes.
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
    /// The upload that the JSON `bytes` spell.
    public init(_ bytes: [UInt8]) throws(Bluesky.Atproto.Unreadable) {
        let members = try Bluesky.Atproto.Members(bytes)
        self.init(id: try members.string("jobId"), size: try members.integer("partSizeBytes"), count: try members.integer("partCount"))
    }

    /// Where part `number`, counted from 1, starts in the file.
    public func offset(of number: Int) -> Int {
        (number - 1) * size
    }

    /// How many bytes part `number`, counted from 1, holds of a file of `total` bytes: a whole part, or what
    /// is left for the last.
    public func length(of number: Int, in total: Int) -> Int {
        Swift.max(0, Swift.min(size, total - offset(of: number)))
    }
}
