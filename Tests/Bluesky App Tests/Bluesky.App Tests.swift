import Bluesky_App
import IETF_RFC_8259
import ISO_8601
import Testing

@Suite
struct `Bluesky.App Tests` {
    static func text(_ value: IETF.RFC.`8259`.Value) -> String {
        String(decoding: IETF.RFC.`8259`.Encode.encode(value), as: UTF8.self)
    }

    static let blob = Bluesky.Atproto.Repo.Blob(link: "bafkreiinvented", type: "video/mp4", size: 1024)

    @Test
    func `a post's record names its type, text and moment, and leaves out what it does not carry`() throws {
        let created = try ISO.`8601`.DateTime(year: 2026, month: 12, day: 7, hour: 9, minute: 30)
        let plain = try #require(Bluesky.App.Feed.Post(text: "A lantern in the fog.", created: created))
        #expect(Self.text(plain.json) == #"{"$type":"app.bsky.feed.post","text":"A lantern in the fog.","createdAt":"\#(created)"}"#)
        #expect(created.description.hasSuffix("Z"))
        #expect(Bluesky.App.Feed.Post.collection == "app.bsky.feed.post")
    }

    @Test
    func `a post with a link and a video carries the facet over the link's bytes and the video embed`() throws {
        let created = try ISO.`8601`.DateTime(year: 2026, month: 12, day: 7)
        let text = "Café: https://lantern.example/a"
        let start = Array(text.utf8).count - "https://lantern.example/a".utf8.count
        #expect(start == 7)
        let facet = Bluesky.App.Richtext.Facet(start: start, end: text.utf8.count, features: [.link("https://lantern.example/a")])
        let aspect = try #require(Bluesky.App.Embed.Aspect(width: 1080, height: 1920))
        let video = Bluesky.App.Embed.Video(video: Self.blob, aspect: aspect, alt: "A lantern.")
        let post = try #require(Bluesky.App.Feed.Post(text: text, created: created, languages: ["nl"], facets: [facet], video: video))
        let expected =
            #"{"$type":"app.bsky.feed.post","text":"Café: https://lantern.example/a","createdAt":"\#(created)","langs":["nl"],"#
            + #""facets":[{"index":{"byteStart":7,"byteEnd":32},"features":[{"$type":"app.bsky.richtext.facet#link","uri":"https://lantern.example/a"}]}],"#
            + #""embed":{"$type":"app.bsky.embed.video","video":{"$type":"blob","ref":{"$link":"bafkreiinvented"},"mimeType":"video/mp4","size":1024},"#
            + #""alt":"A lantern.","aspectRatio":{"width":1080,"height":1920}}}"#
        #expect(Self.text(post.json) == expected)
    }

    @Test
    func `a post is refused past 300 graphemes, past 3000 bytes, and past 3 languages`() throws {
        let created = try ISO.`8601`.DateTime(year: 2026, month: 12, day: 7)
        #expect(Bluesky.App.Feed.Post(text: String(repeating: "a", count: 300), created: created) != nil)
        #expect(Bluesky.App.Feed.Post(text: String(repeating: "a", count: 301), created: created) == nil)
        #expect(Bluesky.App.Feed.Post(text: String(repeating: "👩‍👩‍👧‍👦", count: 121), created: created) == nil)
        #expect(Bluesky.App.Feed.Post(text: "a", created: created, languages: ["nl", "en", "de", "fr"]) == nil)
    }

    @Test
    func `a mention and a tag are features of their own, and a shape needs both sides at least 1`() throws {
        let did = try #require(Bluesky.Atproto.DID("did:plc:invented"))
        #expect(Self.text(Bluesky.App.Richtext.Facet.Feature.mention(did).json) == #"{"$type":"app.bsky.richtext.facet#mention","did":"did:plc:invented"}"#)
        #expect(Self.text(Bluesky.App.Richtext.Facet.Feature.tag("law").json) == #"{"$type":"app.bsky.richtext.facet#tag","tag":"law"}"#)
        #expect(Bluesky.App.Embed.Aspect(width: 0, height: 9) == nil)
        #expect(Bluesky.App.Embed.Video.limit == 300_000_000 && Bluesky.App.Embed.Video.type == "video/mp4")
    }

    @Test
    func `uploadVideo and getJobStatus: the parameters are escaped, and a job reads from either reply`() throws {
        let did = try #require(Bluesky.Atproto.DID("did:plc:invented"))
        #expect(Bluesky.App.Video.Upload(did: did, name: "a film (1).mp4").query == "did=did:plc:invented&name=a%20film%20%281%29.mp4")
        #expect(Bluesky.App.Video.Upload.method == "app.bsky.video.uploadVideo")
        #expect(Bluesky.App.Video.Job.Lookup(id: "job/1").query == "jobId=job%2F1")
        #expect(Bluesky.App.Video.Job.Lookup.method == "app.bsky.video.getJobStatus")
        let running = try Bluesky.App.Video.Job(Array(#"{"jobStatus":{"jobId":"j1","did":"did:plc:invented","state":"JOB_STATE_ENCODING","progress":40}}"#.utf8))
        #expect(running == .init(id: "j1", state: .init(rawValue: "JOB_STATE_ENCODING")))
        #expect(running.state != .completed && running.state != .failed)
        let done = #"{"jobStatus":{"jobId":"j1","did":"did:plc:invented","state":"JOB_STATE_COMPLETED","blob":{"$type":"blob","ref":{"$link":"bafkreiinvented"},"mimeType":"video/mp4","size":1024}}}"#
        #expect(try Bluesky.App.Video.Job(Array(done.utf8)) == .init(id: "j1", state: .completed, blob: Self.blob))
        let known =
            #"{"jobId":"j1","did":"did:plc:invented","state":"JOB_STATE_COMPLETED","error":"already_exists","message":"Video already processed","#
            + #""blob":{"$type":"blob","ref":{"$link":"bafkreiinvented"},"mimeType":"video/mp4","size":1024}}"#
        #expect(try Bluesky.App.Video.Job(Array(known.utf8)) == .init(id: "j1", state: .completed, blob: Self.blob, error: "already_exists", message: "Video already processed"))
        let failed = try Bluesky.App.Video.Job(
            Array(#"{"jobStatus":{"jobId":"j1","did":"did:plc:invented","state":"JOB_STATE_FAILED","error":"too large","failureCode":"pds_upload_unsupported_blob_size"}}"#.utf8)
        )
        #expect(failed.state == .failed && failed.error == "too large" && failed.code == "pds_upload_unsupported_blob_size")
        #expect(throws: Bluesky.Atproto.Unreadable("jobId")) { try Bluesky.App.Video.Job(Array(#"{"jobStatus":{"state":"X"}}"#.utf8)) }
    }

    @Test
    func `getUploadLimits: the reply says whether the account may upload and what remains`() throws {
        let limits = try Bluesky.App.Video.Limits(Array(#"{"canUpload":true,"remainingDailyVideos":24,"remainingDailyBytes":9000000000}"#.utf8))
        #expect(limits == .init(allowed: true, videos: 24, bytes: 9_000_000_000))
        let refused = try Bluesky.App.Video.Limits(Array(#"{"canUpload":false,"message":"Verify your email first"}"#.utf8))
        #expect(refused == .init(allowed: false, message: "Verify your email first"))
        #expect(throws: Bluesky.Atproto.Unreadable("canUpload")) { try Bluesky.App.Video.Limits(Array("{}".utf8)) }
        #expect(Bluesky.App.Video.Limits.method == "app.bsky.video.getUploadLimits" && Bluesky.App.Video.host == "video.bsky.app")
    }

    @Test
    func `an upload in parts: the start, a part, the end, and where each part lies in the file`() throws {
        let start = Bluesky.App.Video.Parts.Start(size: 25, name: "a film.mp4", width: 1080, height: 1350)
        let spelled = try Bluesky.Atproto.Members(start.bytes)
        #expect(try spelled.integer("sizeBytes") == 25 && spelled.string("mimeType") == "video/mp4" && spelled.string("name") == "a film.mp4")
        #expect(try spelled.integer("width") == 1080 && spelled.integer("height") == 1350)
        #expect(try Bluesky.Atproto.Members(Bluesky.App.Video.Parts.Start(size: 1, name: "f").bytes)["width"] == nil)
        let reply = #"{"jobId":"u/1","partSizeBytes":10,"partCount":3,"expiresAt":"2026-12-07T18:00:00Z"}"#
        let parts = try Bluesky.App.Video.Parts(Array(reply.utf8))
        #expect(parts == .init(id: "u/1", size: 10, count: 3))
        #expect((1...3).map { parts.offset(of: $0) } == [0, 10, 20] && (1...4).map { parts.length(of: $0, in: 25) } == [10, 10, 5, 0])
        #expect(Bluesky.App.Video.Parts.Part(id: parts.id, number: 3).query == "jobId=u%2F1&partNumber=3")
        #expect(String(decoding: Bluesky.App.Video.Parts.End(id: "u/1").bytes, as: UTF8.self).contains(#""jobId":"#))
        #expect(throws: Bluesky.Atproto.Unreadable("partSizeBytes")) { try Bluesky.App.Video.Parts(Array(#"{"jobId":"u"}"#.utf8)) }
        #expect(Bluesky.App.Video.Parts.Start.method == "app.bsky.video.startUpload" && Bluesky.App.Video.Parts.Part.method == "app.bsky.video.uploadPart")
        #expect(Bluesky.App.Video.Parts.End.finish == "app.bsky.video.finishUpload" && Bluesky.App.Video.Parts.End.abort == "app.bsky.video.abortUpload")
    }
}
