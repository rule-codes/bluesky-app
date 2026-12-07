public import Bluesky_Atproto
import IETF_RFC_8259

extension Bluesky.App.Video {
    /// What the account may still upload today, the reply of `app.bsky.video.getUploadLimits`: whether it may
    /// upload at all, how many videos and bytes remain, and the service's words when it may not.
    public struct Limits: Sendable, Hashable {
        public let allowed: Bool
        public let videos: Int?
        public let bytes: Int?
        public let message: String?

        public init(allowed: Bool, videos: Int? = nil, bytes: Int? = nil, message: String? = nil) {
            self.allowed = allowed
            self.videos = videos
            self.bytes = bytes
            self.message = message
        }
    }
}

extension Bluesky.App.Video.Limits {
    /// The query's name; it is called with GET.
    public static let method = "app.bsky.video.getUploadLimits"

    /// The limits that the JSON `bytes` spell.
    public init(_ bytes: [UInt8]) throws(Bluesky.Atproto.Unreadable) {
        let members = try Bluesky.Atproto.Members(bytes)
        guard let allowed = members["canUpload"]?.bool else { throw Bluesky.Atproto.Unreadable("canUpload") }
        self.init(
            allowed: allowed,
            videos: members["remainingDailyVideos"]?.number?.int,
            bytes: members["remainingDailyBytes"]?.number?.int,
            message: members["message"]?.string
        )
    }
}
