extension Bluesky.App.Video.Parts {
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
    public static let method = "app.bsky.video.uploadPart"

    public static let type = "application/octet-stream"

    public var query: String {
        "jobId=\(Bluesky.App.Video.escaped(id))&partNumber=\(number)"
    }
}
