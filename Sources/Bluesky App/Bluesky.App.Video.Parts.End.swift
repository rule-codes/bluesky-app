import IETF_RFC_8259

extension Bluesky.App.Video.Parts {
    public struct End: Sendable, Hashable {
        public let id: String

        public init(id: String) {
            self.id = id
        }
    }
}

extension Bluesky.App.Video.Parts.End {
    public static let finish = "app.bsky.video.finishUpload"

    public static let abort = "app.bsky.video.abortUpload"

    public var bytes: [UInt8] {
        IETF.RFC.`8259`.Encode.encode(["jobId": .string(id)])
    }
}
