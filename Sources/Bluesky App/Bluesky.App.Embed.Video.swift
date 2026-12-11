public import Bluesky_Atproto
public import IETF_RFC_8259

extension Bluesky.App.Embed {
    public struct Video: Sendable, Hashable {
        public let video: Bluesky.Atproto.Repo.Blob
        public let aspect: Aspect?
        public let alt: String?

        public init(video: Bluesky.Atproto.Repo.Blob, aspect: Aspect? = nil, alt: String? = nil) {
            self.video = video
            self.aspect = aspect
            self.alt = alt
        }
    }
}

extension Bluesky.App.Embed.Video {
    public static let type = "video/mp4"

    public static let limit = 300_000_000

    public var json: IETF.RFC.`8259`.Value {
        var members: [(key: String, value: IETF.RFC.`8259`.Value)] = [("$type", "app.bsky.embed.video"), ("video", video.json)]
        if let alt { members.append(("alt", .string(alt))) }
        if let aspect { members.append(("aspectRatio", aspect.json)) }
        return .object(.init(members))
    }
}
