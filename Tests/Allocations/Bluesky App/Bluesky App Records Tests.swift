#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Bluesky_App
    import Testing

    extension Allocations {
        static let job = Array(#"{"jobStatus":{"jobId":"j1","state":"JOB_STATE_ENCODING","progress":40}}"#.utf8)
        static let limits = Array(#"{"canUpload":true,"remainingDailyVideos":24}"#.utf8)
        static let parts = Array(#"{"jobId":"u1","partSizeBytes":5242880,"partCount":2}"#.utf8)

        @Test
        func `Reading a reply parses its JSON members`() {
            Self.record("Bluesky.App.Video.Job.init(_:)", expected: 8) {
                do throws(Bluesky.Atproto.Unreadable) { Benchmark.consume(try Bluesky.App.Video.Job(Self.job)) } catch {}
            }
            Self.record("Bluesky.App.Video.Limits.init(_:)", expected: 5) {
                do throws(Bluesky.Atproto.Unreadable) { Benchmark.consume(try Bluesky.App.Video.Limits(Self.limits)) } catch {}
            }
            Self.record("Bluesky.App.Video.Parts.init(_:)", expected: 5) {
                do throws(Bluesky.Atproto.Unreadable) { Benchmark.consume(try Bluesky.App.Video.Parts(Self.parts)) } catch {}
            }
        }

        @Test
        func `A record builds its JSON value and its bytes`() {
            let feature = Bluesky.App.Richtext.Facet.Feature.link("https://lantern.example/a")
            let facet = Bluesky.App.Richtext.Facet(start: 0, end: 25, features: [feature])
            Self.record("Bluesky.App.Richtext.Facet.Feature.json", expected: 1) { Benchmark.consume(feature.json) }
            Self.record("Bluesky.App.Richtext.Facet.json", expected: 5) { Benchmark.consume(facet.json) }
            Self.record("Bluesky.App.Video.Parts.End.bytes", expected: 3) { Benchmark.consume(Bluesky.App.Video.Parts.End(id: "j1").bytes) }
            Self.record("Bluesky.App.Video.Parts.Start.bytes", expected: 4) {
                Benchmark.consume(Bluesky.App.Video.Parts.Start(size: 1024, name: "a film.mp4").bytes)
            }
        }
    }
#endif
