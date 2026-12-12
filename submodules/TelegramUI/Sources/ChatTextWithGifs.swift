import Foundation
import TelegramCore
import AccountContext
import EntityKeyboard

/// The text being sent and the GIFs picked for it in the keyboard's GIF panel, as one message: an album of the GIFs
/// with the text as its caption.
///
/// The server takes no albums of GIF documents (`messages.sendMultiMedia` answers MEDIA_EMPTY), so each GIF goes as a
/// silent looping video (its own file, uploaded anew without the animated attribute), which albums do take. Nil when
/// the send is not a single plain text message or none of the GIFs is downloaded yet: then the text goes as it is.
func chatTextWithGifsAlbumMessages(context: AccountContext, messages: [EnqueueMessage], gifs: [GifPagerContentComponent.Item]) -> [EnqueueMessage]? {
    guard messages.count == 1, !gifs.isEmpty, case let .message(text, attributes, inlineStickers, mediaReference, threadId, replyToMessageId, replyToStoryId, _, correlationId, bubbleUpEmojiOrStickersets) = messages[0], mediaReference == nil else {
        return nil
    }
    
    var files: [TelegramMediaFile] = []
    for gif in gifs.prefix(10) {
        let source = gif.file.media
        guard let path = context.engine.resources.completedResourcePath(id: EngineMediaResource.Id(source.resource.id)), let size = (try? FileManager.default.attributesOfItem(atPath: path)[.size] as? NSNumber)?.int64Value else {
            continue
        }
        // A file of its own, with no cloud thumbnails: those carry the GIF's file reference, which may have expired by
        // now, and the upload would wait on them. The cached file is copied in the media box, not read: on APFS the copy
        // is a clone, so sending does not load the GIFs into memory on the main thread.
        let resource = LocalFileMediaResource(fileId: Int64.random(in: Int64.min ... Int64.max), size: size)
        context.engine.resources.copyResourceData(from: EngineMediaResource.Id(source.resource.id), to: EngineMediaResource.Id(resource.id), synchronous: true)
        
        var fileAttributes: [TelegramMediaFileAttribute] = []
        var hasVideo = false
        for attribute in source.attributes {
            switch attribute {
            case .Animated:
                continue
            case let .Video(duration, size, flags, preloadSize, coverTime, videoCodec):
                hasVideo = true
                var flags = flags
                flags.insert(.isSilent)
                flags.remove(.instantRoundVideo)
                fileAttributes.append(.Video(duration: duration, size: size, flags: flags, preloadSize: preloadSize, coverTime: coverTime, videoCodec: videoCodec))
            default:
                fileAttributes.append(attribute)
            }
        }
        if !hasVideo {
            fileAttributes.append(.Video(duration: 0.0, size: source.dimensions ?? PixelDimensions(width: 320, height: 320), flags: [.isSilent], preloadSize: nil, coverTime: nil, videoCodec: nil))
        }
        files.append(TelegramMediaFile(fileId: EngineMedia.Id(namespace: Namespaces.Media.LocalFile, id: Int64.random(in: Int64.min ... Int64.max)), partialReference: nil, resource: resource, previewRepresentations: [], videoThumbnails: [], immediateThumbnailData: source.immediateThumbnailData, mimeType: "video/mp4", size: size, attributes: fileAttributes, alternativeRepresentations: []))
    }
    if files.isEmpty {
        return nil
    }
    
    let groupingKey = Int64.random(in: Int64.min ... Int64.max)
    return files.enumerated().map { index, file -> EnqueueMessage in
        let isFirst = index == 0
        return .message(text: isFirst ? text : "", attributes: isFirst ? attributes : [], inlineStickers: isFirst ? inlineStickers : [:], mediaReference: .standalone(media: file), threadId: threadId, replyToMessageId: isFirst ? replyToMessageId : nil, replyToStoryId: isFirst ? replyToStoryId : nil, localGroupingKey: files.count > 1 ? groupingKey : nil, correlationId: isFirst ? correlationId : nil, bubbleUpEmojiOrStickersets: isFirst ? bubbleUpEmojiOrStickersets : [])
    }
}
