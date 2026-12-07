extension Bluesky.App.Video.Job {
    /// The state of a job. Every value other than ``completed`` and ``failed`` means the job is still in process.
    public struct State: Sendable, Hashable, RawRepresentable {
        public let rawValue: String

        public init(rawValue: String) {
            self.rawValue = rawValue
        }
    }
}

extension Bluesky.App.Video.Job.State {
    public static let completed = Self(rawValue: "JOB_STATE_COMPLETED")
    public static let failed = Self(rawValue: "JOB_STATE_FAILED")
}
