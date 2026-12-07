import IETF_RFC_8259

extension Bluesky.App.Video.Parts {
    /// The input of `app.bsky.video.finishUpload` and of `app.bsky.video.abortUpload`: the upload's job. The
    /// reply to a finish holds the ``Bluesky/App/Video/Job`` that prepares the video.
    public struct End: Sendable, Hashable {
        public let id: String

        public init(id: String) {
            self.id = id
        }
    }
}

extension Bluesky.App.Video.Parts.End {
    /// The procedure that puts the parts together; it is called with POST, and may be called again.
    public static let finish = "app.bsky.video.finishUpload"

    /// The procedure that gives the upload up and frees what it holds of the day's allowance; it is called
    /// with POST.
    public static let abort = "app.bsky.video.abortUpload"

    /// The input as UTF-8 JSON.
    public var bytes: [UInt8] {
        IETF.RFC.`8259`.Encode.encode(["jobId": .string(id)])
    }
}
