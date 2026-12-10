import Foundation
import Postbox

/// A comment written over a forwarded message. The chat shows it in the forward's own bubble, below
/// the forwarded content, instead of as a separate message sent before the forward.
public final class ForwardCommentMessageAttribute: MessageAttribute {
    /// `messages.forwardMessages` has no field for a comment yet. Until the server stores one, the
    /// `--forward-comment-stub` launch argument stands in for it: a forward with a comment is not
    /// sent, it stays on this device and is marked as sent. Without the argument a comment is sent
    /// as a separate message, as before.
    public static let isServerStubEnabled: Bool = ProcessInfo.processInfo.arguments.contains("--forward-comment-stub")
    
    public let text: String
    public let entities: [MessageTextEntity]
    
    public init(text: String, entities: [MessageTextEntity]) {
        self.text = text
        self.entities = entities
    }
    
    required public init(decoder: PostboxDecoder) {
        self.text = decoder.decodeStringForKey("text", orElse: "")
        self.entities = decoder.decodeObjectArrayWithDecoderForKey("entities")
    }
    
    public func encode(_ encoder: PostboxEncoder) {
        encoder.encodeString(self.text, forKey: "text")
        encoder.encodeObjectArray(self.entities, forKey: "entities")
    }
}
