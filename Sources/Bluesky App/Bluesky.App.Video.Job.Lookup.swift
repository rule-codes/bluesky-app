extension Bluesky.App.Video.Job {
    /// The parameter of `app.bsky.video.getJobStatus`: the job.
    public struct Lookup: Sendable, Hashable {
        public let id: String

        public init(id: String) {
            self.id = id
        }
    }
}

extension Bluesky.App.Video.Job.Lookup {
    /// The query's name; it is called with GET.
    public static let method = "app.bsky.video.getJobStatus"

    /// The parameter as a query string, without the question mark.
    public var query: String {
        "jobId=\(Bluesky.App.Video.escaped(id))"
    }
}
