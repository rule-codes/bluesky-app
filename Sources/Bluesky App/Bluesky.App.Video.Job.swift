public import Bluesky_Atproto
import IETF_RFC_8259

extension Bluesky.App.Video {
    /// Where the video service stands with one video (`app.bsky.video.defs#jobStatus`): the job, its state, the
    /// blob once the prepared video is on the account's data server, and what went wrong when it failed: the
    /// service's error, its machine-readable code and its message.
    public struct Job: Sendable, Hashable {
        public let id: String
        public let state: State
        public let blob: Bluesky.Atproto.Repo.Blob?
        public let error: String?
        public let code: String?
        public let message: String?

        public init(id: String, state: State, blob: Bluesky.Atproto.Repo.Blob? = nil, error: String? = nil, code: String? = nil, message: String? = nil) {
            self.id = id
            self.state = state
            self.blob = blob
            self.error = error
            self.code = code
            self.message = message
        }
    }
}

extension Bluesky.App.Video.Job {
    /// The job that the JSON `bytes` spell: the reply of `app.bsky.video.uploadVideo` and
    /// `app.bsky.video.getJobStatus`, which hold it as `jobStatus`, or the job itself, as the service answers an
    /// upload of a video it already has.
    public init(_ bytes: [UInt8]) throws(Bluesky.Atproto.Unreadable) {
        let outer = try Bluesky.Atproto.Members(bytes)
        let members = outer["jobStatus"] == nil ? outer : try Bluesky.Atproto.Members(outer["jobStatus"], "jobStatus")
        self.init(
            id: try members.string("jobId"),
            state: State(rawValue: try members.string("state")),
            blob: try members["blob"].map { value throws(Bluesky.Atproto.Unreadable) in try Bluesky.Atproto.Repo.Blob(value) },
            error: members["error"]?.string,
            code: members["failureCode"]?.string,
            message: members["message"]?.string
        )
    }
}
