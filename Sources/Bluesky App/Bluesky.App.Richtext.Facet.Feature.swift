public import Bluesky_Atproto
public import IETF_RFC_8259

extension Bluesky.App.Richtext.Facet {
    /// What an annotated part of a text is: a link to a complete URL, a mention of an account, or a hashtag
    /// without its `#`.
    public enum Feature: Sendable, Hashable {
        case link(String)
        case mention(Bluesky.Atproto.DID)
        case tag(String)
    }
}

extension Bluesky.App.Richtext.Facet.Feature {
    /// The feature as the JSON value a facet holds.
    public var json: IETF.RFC.`8259`.Value {
        switch self {
        case .link(let uri): ["$type": "app.bsky.richtext.facet#link", "uri": .string(uri)]
        case .mention(let did): ["$type": "app.bsky.richtext.facet#mention", "did": .string(did.description)]
        case .tag(let tag): ["$type": "app.bsky.richtext.facet#tag", "tag": .string(tag)]
        }
    }
}
