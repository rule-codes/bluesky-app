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
        "jobId=\(Bluesky.App.Video.escaped(id))"
    }
}
