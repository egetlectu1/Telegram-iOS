import Foundation
import Postbox
import SwiftSignalKit

/// A comment written over a forwarded message. The chat shows it in the forward's own bubble, below
/// the forwarded content, instead of as a separate message sent before the forward.
public final class ForwardCommentMessageAttribute: MessageAttribute {
    private static let serverStubValue = Atomic<Bool>(value: false)
    /// `messages.forwardMessages` has no field for a comment yet. Until the server stores one, the
    /// "Forward comment: server stub" debug switch stands in for it: a forward with a comment is not
    /// sent, it stays on this device and is marked as sent. With the switch off a comment is sent as
    /// a separate message, as before. Set by the app from its experimental settings.
    public static var isServerStubEnabled: Bool {
        get {
            return serverStubValue.with { $0 }
        }
        set {
            let _ = serverStubValue.swap(newValue)
        }
    }
    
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
