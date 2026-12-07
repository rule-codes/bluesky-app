# bluesky-app

Use this package when a program writes a Bluesky post: it gives the post record, its rich text facets, its video embed and the requests and replies of Bluesky's video service as types. It sends nothing; pair it with an HTTP client of your own.

The sources are the `app.bsky` lexicons of `bluesky-social/bsky`, read at commit `86531de`, and Bluesky's guide to uploading video.

## Laws

- `Bluesky.App.Feed.Post` holds a text of at most 300 graphemes and 3000 UTF-8 bytes and at most 3 languages; a longer one is not a post. Its `json` is the record: `$type`, `text`, `createdAt`, and `langs`, `facets` and `embed` only when it carries them.
- `Bluesky.App.Richtext.Facet` covers bytes of the text's UTF-8, from `start` up to and not including `end`. A link is clickable only where a facet says so.
- `Bluesky.App.Embed.Video` names the blob of an mp4 file of at most 300,000,000 bytes, with its shape and its description when given.
- `Bluesky.App.Video.Job` reads from the reply of `uploadVideo` and `getJobStatus`, and from the bare job the service answers for a video it already has. A state other than `completed` and `failed` means the job is still in process.
- A request type gives its method's name and its `query`, with every value escaped.
