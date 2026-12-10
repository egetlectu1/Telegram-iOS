import Foundation
import UIKit
import Display
import AccountContext
import SwiftSignalKit
import TelegramCore
import ContextUI
import PeerInfoVisualMediaPaneNode
import TelegramPresentationData
import EmojiTextAttachmentView
import AnimationCache
import MultiAnimationRenderer

extension PeerInfoScreenNode {
    func displayGiftsContextMenu(source: ContextReferenceContentNode, gesture: ContextGesture?) {
        guard let currentPaneKey = self.paneContainerNode.currentPaneKey, case .gifts = currentPaneKey else {
            return
        }
        guard let pane = self.paneContainerNode.currentPane?.node as? PeerInfoGiftsPaneNode else {
            return
        }
        guard let controller = self.controller else {
            return
        }
        guard let data = self.data else {
            return
        }
        
        let giftsContext = pane.giftsContext
        let context = self.context
        
        var hasVisibility = false
        if case let .channel(channel) = data.peer, channel.hasPermission(.sendSomething) {
            hasVisibility = true
        } else if data.peer?.id == self.context.account.peerId {
            hasVisibility = true
        }
        
        let isCollection = giftsContext.collectionId != nil
            
        let strings = self.presentationData.strings
        let items: Signal<ContextController.Items, NoError> = giftsContext.state
        |> map { state in
            var hasPinnedGifts = false
            for gift in state.gifts {
                if gift.pinnedToTop {
                    hasPinnedGifts = true
                    break
                }
            }
            return (state.filter, state.sorting, hasPinnedGifts || isCollection)
        }
        |> distinctUntilChanged(isEqual: { lhs, rhs -> Bool in
            let filterEquals = lhs.0 == rhs.0
            let sortingEquals = lhs.1 == rhs.1
            let canReorderEquals = lhs.2 == rhs.2
            return filterEquals && sortingEquals && canReorderEquals
        })
        |> map { [weak pane, weak giftsContext, weak self] filter, sorting, canReorder -> ContextController.Items in
            var items: [ContextMenuItem] = []
                        
            if hasVisibility {
                if let pane, case .all = pane.currentCollection {
                    items.append(.action(ContextMenuActionItem(text: strings.PeerInfo_Gifts_AddCollection, icon: { theme in
                        return generateTintedImage(image: UIImage(bundleImageName: "Peer Info/Gifts/AddCollection"), color: theme.contextMenu.primaryColor)
                    }, action: { [weak pane] _, f in
                        f(.default)
                        
                        if let pane {
                            pane.createCollection()
                        }
                    })))
                } else {
                    items.append(.action(ContextMenuActionItem(text: strings.PeerInfo_Gifts_AddGifts, icon: { theme in
                        return generateTintedImage(image: UIImage(bundleImageName: "Peer Info/Gifts/AddGift"), color: theme.contextMenu.primaryColor)
                    }, action: { [weak pane] _, f in
                        f(.default)
                        
                        if let pane, case let .collection(id) = pane.currentCollection {
                            pane.addGiftsToCollection(id: id)
                        }
                    })))
                }

                if canReorder {
                    items.append(.action(ContextMenuActionItem(text: strings.PeerInfo_Gifts_Reorder, icon: { theme in
                        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/ReorderItems"), color: theme.contextMenu.primaryColor)
                    }, action: { [weak pane] _, f in
                        f(.default)
                        
                        if let pane {
                            pane.beginReordering()
                        }
                    })))
                }
                
                if let pane, case let .collection(id) = pane.currentCollection {
                    items.append(.action(ContextMenuActionItem(text: strings.PeerInfo_Gifts_DeleteCollection, textColor: .destructive, icon: { theme in
                        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/Delete"), color: theme.contextMenu.destructiveColor)
                    }, action: { [weak pane] _, f in
                        f(.default)
                        
                        if let pane {
                            pane.deleteCollection(id: id)
                        }
                    })))
                }
            }
            
            if let pane, case let .collection(id) = pane.currentCollection, let addressName = data.peer?.addressName, !addressName.isEmpty {
                let shareAction: ContextMenuItem = .action(ContextMenuActionItem(text: strings.PeerInfo_Gifts_ShareCollection, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/Forward"), color: theme.contextMenu.primaryColor)
                }, action: { [weak self] _, f in
                    f(.default)
                    self?.openShareLink(url: "https://t.me/\(addressName)/c/\(id)")
                }))
                if items.isEmpty {
                    items.append(shareAction)
                } else {
                    items.insert(shareAction, at: 1)
                }
            }
            
            if !items.isEmpty {
                items.append(.separator)
            }
            
            if let pane, case .all = pane.currentCollection {
                items.append(.action(ContextMenuActionItem(text: sorting == .date ? strings.PeerInfo_Gifts_SortByValue : strings.PeerInfo_Gifts_SortByDate, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: sorting == .date ? "Peer Info/SortValue" : "Peer Info/SortDate"), color: theme.contextMenu.primaryColor)
                }, action: { [weak giftsContext] _, f in
                    f(.default)
                    
                    giftsContext?.updateSorting(sorting == .date ? .value : .date)
                })))
                
                items.append(contentsOf: giftsAttributeFilterItems(context: context, pane: pane, strings: strings))
            
                items.append(.separator)
            }
            
            let toggleFilter: (ProfileGiftsContext.Filters) -> Void = { [weak giftsContext] value in
                var updatedFilter = filter
                if updatedFilter.contains(value) {
                    updatedFilter.remove(value)
                } else {
                    updatedFilter.insert(value)
                }
                // Only unique gifts can be on sale: On Sale needs Unique, and dropping Unique drops On Sale.
                if value == .onTonSale && updatedFilter.contains(.onTonSale) {
                    updatedFilter.insert(.unique)
                } else if value == .unique && !updatedFilter.contains(.unique) {
                    updatedFilter.remove(.onTonSale)
                }
                if !updatedFilter.contains(.unlimited) && !updatedFilter.contains(.limitedUpgradable) && !updatedFilter.contains(.limitedNonUpgradable) && !updatedFilter.contains(.unique) {
                    updatedFilter.insert(.unlimited)
                }
                if !updatedFilter.contains(.displayed) && !updatedFilter.contains(.hidden) {
                    if value == .displayed {
                        updatedFilter.insert(.hidden)
                    } else {
                        updatedFilter.insert(.displayed)
                    }
                }
                giftsContext?.updateFilter(updatedFilter)
            }
            
            let switchToFilter: (ProfileGiftsContext.Filters) -> Void = { [weak giftsContext] value in
                var updatedFilter = filter
                updatedFilter.remove(.unlimited)
                updatedFilter.remove(.limitedUpgradable)
                updatedFilter.remove(.limitedNonUpgradable)
                updatedFilter.remove(.unique)
                updatedFilter.remove(.onTonSale)
                if value == .onTonSale {
                    updatedFilter.insert(.unique)
                }
                updatedFilter.insert(value)
                giftsContext?.updateFilter(updatedFilter)
            }
            
            let switchToVisiblityFilter: (ProfileGiftsContext.Filters) -> Void = { [weak giftsContext] value in
                var updatedFilter = filter
                updatedFilter.remove(.hidden)
                updatedFilter.remove(.displayed)
                updatedFilter.insert(value)
                giftsContext?.updateFilter(updatedFilter)
            }
            
            items.append(.action(ContextMenuActionItem(text: strings.PeerInfo_Gifts_Unlimited, icon: { theme in
                return filter.contains(.unlimited) ? generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/Check"), color: theme.contextMenu.primaryColor) : UIImage()
            }, action: { _, f in
                toggleFilter(.unlimited)
            }, longPressAction: { _, f in
                switchToFilter(.unlimited)
            })))
            items.append(.action(ContextMenuActionItem(text: strings.PeerInfo_Gifts_Limited, icon: { theme in
                return filter.contains(.limitedNonUpgradable) ? generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/Check"), color: theme.contextMenu.primaryColor) : UIImage()
            }, action: { _, f in
                toggleFilter(.limitedNonUpgradable)
            }, longPressAction: { _, f in
                switchToFilter(.limitedNonUpgradable)
            })))
            items.append(.action(ContextMenuActionItem(text: strings.PeerInfo_Gifts_Upgradable, icon: { theme in
                return filter.contains(.limitedUpgradable) ? generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/Check"), color: theme.contextMenu.primaryColor) : UIImage()
            }, action: { _, f in
                toggleFilter(.limitedUpgradable)
            }, longPressAction: { _, f in
                switchToFilter(.limitedUpgradable)
            })))
            items.append(.action(ContextMenuActionItem(text: strings.PeerInfo_Gifts_Unique, icon: { theme in
                return filter.contains(.unique) ? generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/Check"), color: theme.contextMenu.primaryColor) : UIImage()
            }, action: { _, f in
                toggleFilter(.unique)
            }, longPressAction: { _, f in
                switchToFilter(.unique)
            })))
            items.append(.action(ContextMenuActionItem(text: strings.PeerInfo_Gifts_OnSale, icon: { theme in
                return filter.contains(.onTonSale) ? generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/Check"), color: theme.contextMenu.primaryColor) : UIImage()
            }, action: { _, f in
                toggleFilter(.onTonSale)
            }, longPressAction: { _, f in
                switchToFilter(.onTonSale)
            })))
            
            if hasVisibility {
                items.append(.separator)
                
                items.append(.action(ContextMenuActionItem(text: strings.PeerInfo_Gifts_Displayed, icon: { theme in
                    return filter.contains(.displayed) ? generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/Check"), color: theme.contextMenu.primaryColor) : UIImage()
                }, action: { _, f in
                    toggleFilter(.displayed)
                }, longPressAction: { _, f in
                    switchToVisiblityFilter(.displayed)
                })))
                items.append(.action(ContextMenuActionItem(text: strings.PeerInfo_Gifts_Hidden, icon: { theme in
                    return filter.contains(.hidden) ? generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/Check"), color: theme.contextMenu.primaryColor) : UIImage()
                }, action: { _, f in
                    toggleFilter(.hidden)
                }, longPressAction: { _, f in
                    switchToVisiblityFilter(.hidden)
                })))
            }
            
            return ContextController.Items(content: .list(items))
        }
        
        var sourceView: UIView = source.view
        if let containerView = self.controller?.navigationBar?.navigationButtonContextContainer(sourceView: sourceView) {
            sourceView = containerView
        }
        
        let contextController = makeContextController(presentationData: self.presentationData, source: .reference(PeerInfoContextReferenceContentSource(controller: controller, sourceView: sourceView)), items: items, gesture: gesture)
        // A touch outside the menu only dismisses it, on the bar too: the sort button does not open the menu again.
        contextController.passthroughTouchEvent = { [weak self] _, _ in
            guard self != nil else {
                return .ignore
            }
            return .dismiss(consume: true, result: nil)
        }
        self.mediaGalleryContextMenu = contextController
        controller.presentInGlobalOverlay(contextController)
    }
}

/// "Model ›" and "Backdrop ›" in a Gifts tab's sort menu: each opens a page listing the models (or backdrops) of the
/// collectibles on the tab, with how many gifts have each; picking one narrows the tab to those gifts, "All Gifts" on the
/// page undoes it. Nothing when the tab has no collectibles.
private func giftsAttributeFilterItems(context: AccountContext, pane: PeerInfoGiftsPaneNode, strings: PresentationStrings) -> [ContextMenuItem] {
    let options = pane.giftsAttributeOptions()
    if options.models.isEmpty && options.backdrops.isEmpty {
        return []
    }
    let filter = pane.giftsAttributeFilter
    
    let checkIcon: (PresentationTheme) -> UIImage? = { theme in
        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/Check"), color: theme.contextMenu.primaryColor)
    }
    let emptyIcon: (PresentationTheme) -> UIImage? = { _ in
        return UIImage()
    }
    let backItem: (String) -> ContextMenuItem = { title in
        return .action(ContextMenuActionItem(text: title, icon: { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/Back"), color: theme.contextMenu.primaryColor)
        }, iconPosition: .left, action: { c, _ in
            c?.popItems()
        }))
    }
    let apply: (GiftsAttributeFilter) -> Void = { [weak pane] updated in
        pane?.giftsAttributeFilter = updated
    }
    
    func countText(_ count: Int) -> String {
        return "\(count)"
    }
    
    var items: [ContextMenuItem] = []
    
    if !options.models.isEmpty {
        let modelPage: () -> [ContextMenuItem] = {
            var pageItems: [ContextMenuItem] = [backItem(strings.Gift_Store_Filter_Model), .separator]
            pageItems.append(.action(ContextMenuActionItem(text: strings.Gift_Options_Gift_Filter_AllGifts, icon: { _ in nil }, additionalLeftIcon: filter.model == nil ? checkIcon : emptyIcon, action: { _, f in
                f(.default)
                var updated = filter
                updated.model = nil
                apply(updated)
            })))
            for model in options.models {
                // The model's name with its count in italics, and the model's picture (the first frame of its
                // animation) as the row's icon.
                let count = "  \(countText(model.count))"
                let title = model.name + count
                let entities = [MessageTextEntity(range: title.count - count.count ..< title.count, type: .Italic)]
                pageItems.append(.action(ContextMenuActionItem(text: title, entities: entities, icon: { _ in nil }, additionalLeftIcon: filter.model == model.name ? checkIcon : emptyIcon, iconSource: ContextMenuActionItemIconSource(size: CGSize(width: 30.0, height: 30.0), signal: giftModelImage(context: context, file: model.file)), action: { _, f in
                    f(.default)
                    var updated = filter
                    updated.model = model.name
                    apply(updated)
                })))
            }
            return pageItems
        }
        items.append(.action(ContextMenuActionItem(text: strings.Gift_Store_Filter_Model, textLayout: .secondLineWithValue(filter.model ?? strings.Gift_Options_Gift_Filter_AllGifts), icon: { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/Gift"), color: theme.contextMenu.primaryColor)
        }, action: { c, _ in
            c?.pushItems(items: .single(ContextController.Items(content: .list(modelPage()))))
        })))
    }
    
    if !options.backdrops.isEmpty {
        let backdropPage: () -> [ContextMenuItem] = {
            var pageItems: [ContextMenuItem] = [backItem(strings.Gift_Store_Filter_Backdrop), .separator]
            pageItems.append(.action(ContextMenuActionItem(text: strings.Gift_Options_Gift_Filter_AllGifts, icon: { _ in nil }, additionalLeftIcon: filter.backdrop == nil ? checkIcon : emptyIcon, action: { _, f in
                f(.default)
                var updated = filter
                updated.backdrop = nil
                apply(updated)
            })))
            for backdrop in options.backdrops {
                let count = "  \(countText(backdrop.count))"
                let title = backdrop.name + count
                pageItems.append(.action(ContextMenuActionItem(text: title, entities: [MessageTextEntity(range: title.count - count.count ..< title.count, type: .Italic)], icon: { _ in
                    return generateGradientFilledCircleImage(diameter: 24.0, colors: [UIColor(rgb: UInt32(bitPattern: backdrop.innerColor)).cgColor, UIColor(rgb: UInt32(bitPattern: backdrop.outerColor)).cgColor])
                }, additionalLeftIcon: filter.backdrop == backdrop.name ? checkIcon : emptyIcon, action: { _, f in
                    f(.default)
                    var updated = filter
                    updated.backdrop = backdrop.name
                    apply(updated)
                })))
            }
            return pageItems
        }
        let selectedBackdrop = options.backdrops.first(where: { $0.name == filter.backdrop })
        items.append(.action(ContextMenuActionItem(text: strings.Gift_Store_Filter_Backdrop, textLayout: .secondLineWithValue(filter.backdrop ?? strings.Gift_Options_Gift_Filter_AllGifts), icon: { theme in
            // The chosen backdrop's colours, or the most common one's.
            if let shown = selectedBackdrop ?? options.backdrops.first {
                return generateGradientFilledCircleImage(diameter: 24.0, colors: [UIColor(rgb: UInt32(bitPattern: shown.innerColor)).cgColor, UIColor(rgb: UInt32(bitPattern: shown.outerColor)).cgColor])
            }
            return nil
        }, action: { c, _ in
            c?.pushItems(items: .single(ContextController.Items(content: .list(backdropPage()))))
        })))
    }
    
    return items
}

/// The first frame of a gift model's animation, for a menu row's icon.
private func giftModelImage(context: AccountContext, file: TelegramMediaFile) -> Signal<UIImage?, NoError> {
    return Signal { subscriber in
        return context.animationRenderer.loadFirstFrameAsImage(cache: context.animationCache, itemId: file.resource.id.stringRepresentation, size: CGSize(width: 90.0, height: 90.0), fetch: animationCacheFetchFile(context: context, userLocation: .other, userContentType: .sticker, resource: .media(media: .standalone(media: file), resource: file.resource), type: AnimationCacheAnimationType(file: file), keyframeOnly: true, customColor: nil), completion: { image in
            guard let image else {
                return
            }
            subscriber.putNext(UIImage(cgImage: image, scale: 3.0, orientation: .up))
            subscriber.putCompletion()
        })
    }
    |> deliverOnMainQueue
}
