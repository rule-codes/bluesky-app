public import Bluesky_Atproto
public import IETF_RFC_8259

extension Bluesky.App.Embed {
    /// A video in a record (`app.bsky.embed.video`): the blob of an mp4 file, its shape, and a description for
    /// people who cannot see it.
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
    /// The media type the lexicon accepts.
    public static let type = "video/mp4"

    /// The most bytes the lexicon allows a video file.
    public static let limit = 300_000_000

    /// The embed as the JSON value a record holds.
    public var json: IETF.RFC.`8259`.Value {
        var members: [(key: String, value: IETF.RFC.`8259`.Value)] = [("$type", "app.bsky.embed.video"), ("video", video.json)]
        if let alt { members.append(("alt", .string(alt))) }
        if let aspect { members.append(("aspectRatio", aspect.json)) }
        return .object(.init(members))
    }
}
