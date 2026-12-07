extension Bluesky.App.Video.Parts {
    /// The parameters of `app.bsky.video.uploadPart`: the upload's job and the part's number, counted from 1.
    /// The body is the part's bytes, as `application/octet-stream`. A part may be sent again.
    public struct Part: Sendable, Hashable {
        public let id: String
        public let number: Int

        public init(id: String, number: Int) {
            self.id = id
            self.number = number
        }
    }
}

extension Bluesky.App.Video.Parts.Part {
    /// The procedure's name; it is called with POST.
    public static let method = "app.bsky.video.uploadPart"

    /// The type of the body.
    public static let type = "application/octet-stream"

    /// The parameters as a query string, without the question mark.
    public var query: String {
        "jobId=\(Bluesky.App.Video.escaped(id))&partNumber=\(number)"
    }
}
