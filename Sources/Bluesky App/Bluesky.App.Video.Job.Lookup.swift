extension Bluesky.App.Video.Job {
    public struct Lookup: Sendable, Hashable {
        public let id: String

        public init(id: String) {
            self.id = id
        }
    }
}

extension Bluesky.App.Video.Job.Lookup {
    public static let method = "app.bsky.video.getJobStatus"

    public var query: String {
        var text = "jobId="
        text.reserveCapacity(6 + 3 * id.utf8.count)
        Bluesky.App.Video.escape(id, into: &text)
        return text
    }
}
