import IETF_RFC_8259

extension Bluesky.App.Video.Parts {
    public struct Start: Sendable, Hashable {
        public let size: Int
        public let type: String
        public let name: String
        public let width: Int?
        public let height: Int?

        public init(size: Int, type: String = Bluesky.App.Embed.Video.type, name: String, width: Int? = nil, height: Int? = nil) {
            self.size = size
            self.type = type
            self.name = name
            self.width = width
            self.height = height
        }
    }
}

extension Bluesky.App.Video.Parts.Start {
    public static let method = "app.bsky.video.startUpload"

    public var bytes: [UInt8] {
        var members: [(key: String, value: IETF.RFC.`8259`.Value)] = [
            (key: "sizeBytes", value: .number(.init(size))),
            (key: "mimeType", value: .string(type)),
            (key: "name", value: .string(name)),
        ]
        if let width { members.append((key: "width", value: .number(.init(width)))) }
        if let height { members.append((key: "height", value: .number(.init(height)))) }
        return IETF.RFC.`8259`.Encode.encode(.object(.init(members)))
    }
}
