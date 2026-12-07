public import Bluesky_Atproto

extension Bluesky.App.Video {
    /// The parameters of `app.bsky.video.uploadVideo`, as Bluesky's guide to uploading video gives them: the
    /// account and the file's name. The body is the mp4 file itself, and the reply is a ``Job``.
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
    /// The procedure's name; it is called with POST.
    public static let method = "app.bsky.video.uploadVideo"

    /// The method a service token for an upload is bound to: the video service stores the prepared video on the
    /// account's data server with it.
    public static let bound = "com.atproto.repo.uploadBlob"

    /// The parameters as a query string, without the question mark.
    public var query: String {
        "did=\(did)&name=\(Bluesky.App.Video.escaped(name))"
    }
}
