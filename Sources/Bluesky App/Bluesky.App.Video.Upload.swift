public import Bluesky_Atproto

extension Bluesky.App.Video {
    public struct Upload: Sendable, Hashable {
        public let did: Bluesky.Atproto.DID
        public let name: String

        public init(did: Bluesky.Atproto.DID, name: String) {
            self.did = did
            self.name = name
        }
    }
}

extension Bluesky.App.Video.Upload {
    public static let method = "app.bsky.video.uploadVideo"

    public static let bound = "com.atproto.repo.uploadBlob"

    public var query: String {
        var text = "did=\(did)&name="
        Bluesky.App.Video.escape(name, into: &text)
        return text
    }
}
