import Foundation
import Postbox
import SwiftSignalKit

public extension LocalMessageTags {
    static let ProstoGramDeleted = LocalMessageTags(rawValue: UInt32(1) << 30)
}

private func prostoGramCanPreserve(_ message: Message, transaction: Transaction, accountPeerId: PeerId) -> Bool {
    guard message.id.namespace == Namespaces.Message.Cloud else {
        return false
    }
    let peerNamespace = message.id.peerId.namespace
    guard peerNamespace == Namespaces.Peer.CloudUser || peerNamespace == Namespaces.Peer.CloudGroup || peerNamespace == Namespaces.Peer.CloudChannel else {
        return false
    }
    if message.flags.contains(.CopyProtected) || message.flags.contains(.Unsent) || message.flags.contains(.Failed) || message.flags.contains(.Sending) {
        return false
    }
    if let peer = transaction.getPeer(message.id.peerId), peer.isCopyProtectionEnabled {
        return false
    }
    if let cachedUserData = transaction.getPeerCachedData(peerId: message.id.peerId) as? CachedUserData {
        if cachedUserData.flags.contains(.copyProtectionEnabled) || cachedUserData.flags.contains(.myCopyProtectionEnabled) {
            return false
        }
    }
    for attribute in message.attributes {
        if attribute is AutoremoveTimeoutMessageAttribute || attribute is AutoclearTimeoutMessageAttribute || attribute is EphemeralMessageAttribute || attribute is EphemeralOutgoingMessageAttribute {
            return false
        }
    }
    for media in message.media {
        if media is TelegramMediaAction {
            return false
        }
    }
    return true
}

func prostoGramPreservedDeletedMessages(transaction: Transaction, messageIds: [MessageId], accountPeerId: PeerId) -> [StoreMessage] {
    guard ProstoGramSettingsStore.current(accountPeerId: accountPeerId).showDeletedMessages else {
        return []
    }
    var result: [StoreMessage] = []
    var seen = Set<MessageId>()
    for id in messageIds {
        if seen.contains(id) {
            continue
        }
        seen.insert(id)
        guard let message = transaction.getMessage(id), prostoGramCanPreserve(message, transaction: transaction, accountPeerId: accountPeerId) else {
            continue
        }
        var localTags = message.localTags
        localTags.insert(.ProstoGramDeleted)
        let storeMessage = StoreMessage(
            id: message.id,
            customStableId: nil,
            globallyUniqueId: message.globallyUniqueId,
            groupingKey: message.groupingKey,
            threadId: message.threadId,
            timestamp: message.timestamp,
            flags: StoreMessageFlags(message.flags),
            tags: message.tags,
            globalTags: message.globalTags,
            localTags: localTags,
            forwardInfo: message.forwardInfo.flatMap(StoreMessageForwardInfo.init),
            authorId: message.author?.id,
            text: message.text,
            attributes: message.attributes,
            media: message.media
        )
        result.append(storeMessage)
    }
    return result
}

func prostoGramRestorePreservedMessages(transaction: Transaction, messages: [StoreMessage]) {
    if !messages.isEmpty {
        let _ = transaction.addMessages(messages, location: .Random)
    }
}

public func prostoGramClearDeletedMessages(account: Account) {
    let mediaBox = account.postbox.mediaBox
    let _ = account.postbox.transaction { transaction -> Void in
        let ids = transaction.getMessageIdsWithLocalTag(.ProstoGramDeleted)
        if !ids.isEmpty {
            _internal_deleteMessages(transaction: transaction, mediaBox: mediaBox, ids: ids)
        }
    }.start()
}
