import Foundation
import Postbox

/// A price in Stars on a round video message. Everyone but its sender sees the video locked until
/// they pay the price.
public final class PaidInstantVideoMessageAttribute: MessageAttribute {
    /// The server rejects a round video as paid media (`EXTENDED_MEDIA_TYPE_INVALID`). Until it
    /// accepts one, the `--paid-round-stub` launch argument stands in for it: a paid round is not
    /// sent, it stays on this device and is marked as sent, and paying for one unlocks it here.
    public static let isServerStubEnabled: Bool = ProcessInfo.processInfo.arguments.contains("--paid-round-stub")
    /// With the stub, `--paid-round-viewer` shows the sender's own paid rounds the way a viewer
    /// sees them, so both sides can be tried on one account.
    public static let isViewerPreviewEnabled: Bool = isServerStubEnabled && ProcessInfo.processInfo.arguments.contains("--paid-round-viewer")
    
    public let amount: Int64
    public let isUnlocked: Bool
    
    public init(amount: Int64, isUnlocked: Bool) {
        self.amount = amount
        self.isUnlocked = isUnlocked
    }
    
    required public init(decoder: PostboxDecoder) {
        self.amount = decoder.decodeInt64ForKey("amount", orElse: 0)
        self.isUnlocked = decoder.decodeBoolForKey("unlocked", orElse: false)
    }
    
    public func encode(_ encoder: PostboxEncoder) {
        encoder.encodeInt64(self.amount, forKey: "amount")
        encoder.encodeBool(self.isUnlocked, forKey: "unlocked")
    }
}

public extension Message {
    /// A paid round video this user has not paid for: its video stays hidden.
    var isLockedPaidInstantVideo: Bool {
        guard let attribute = self.attributes.first(where: { $0 is PaidInstantVideoMessageAttribute }) as? PaidInstantVideoMessageAttribute, !attribute.isUnlocked else {
            return false
        }
        return self.flags.contains(.Incoming) || PaidInstantVideoMessageAttribute.isViewerPreviewEnabled
    }
}
