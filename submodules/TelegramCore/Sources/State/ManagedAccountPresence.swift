import Foundation
internal import TelegramApi
import Postbox
import SwiftSignalKit
import MtProtoKit

private typealias SignalKitTimer = SwiftSignalKit.Timer

private final class AccountPresenceManagerImpl {
    private let queue: Queue
    private let network: Network
    let isPerformingUpdate = ValuePromise<Bool>(false, ignoreRepeated: true)

    private var shouldKeepOnlinePresenceDisposable: Disposable?
    private var settingsDisposable: Disposable?
    private var connectionStatusDisposable: Disposable?
    private let currentRequestDisposable = MetaDisposable()
    private var onlineTimer: SignalKitTimer?

    private var baseOnline: Bool = false
    private var isConnected: Bool = false
    private var settings: ProstoGramSettings
    private var lastRequestedOnline: Bool?

    init(queue: Queue, accountPeerId: PeerId, shouldKeepOnlinePresence: Signal<Bool, NoError>, network: Network) {
        self.queue = queue
        self.network = network
        self.settings = ProstoGramSettingsStore.current(accountPeerId: accountPeerId)

        self.shouldKeepOnlinePresenceDisposable = (shouldKeepOnlinePresence
        |> deliverOn(self.queue)).start(next: { [weak self] value in
            guard let self else {
                return
            }
            self.baseOnline = value
            self.applyPresence()
        })

        self.settingsDisposable = (ProstoGramSettingsStore.signal(accountPeerId: accountPeerId)
        |> deliverOn(self.queue)).start(next: { [weak self] value in
            guard let self else {
                return
            }
            self.settings = value
            self.applyPresence()
        })

        self.connectionStatusDisposable = (network.connectionStatus
        |> deliverOn(self.queue)).start(next: { [weak self] status in
            guard let self else {
                return
            }
            let connected: Bool
            switch status {
            case .online(_), .updating(_):
                connected = true
            case .waitingForNetwork, .connecting(_, _):
                connected = false
            }
            self.isConnected = connected
            self.applyPresence()
        })
    }

    deinit {
        assert(self.queue.isCurrent())
        self.shouldKeepOnlinePresenceDisposable?.dispose()
        self.settingsDisposable?.dispose()
        self.connectionStatusDisposable?.dispose()
        self.currentRequestDisposable.dispose()
        self.onlineTimer?.invalidate()
    }

    private func desiredOnline() -> Bool {
        if self.settings.alwaysOnline {
            if self.isConnected {
                return true
            }
            return self.lastRequestedOnline ?? false
        }
        if self.settings.hideOnline {
            return false
        }
        return self.baseOnline
    }

    private func applyPresence() {
        if self.settings.alwaysOnline && !self.isConnected {
            self.onlineTimer?.invalidate()
            self.onlineTimer = nil
            return
        }
        let desired = self.desiredOnline()
        let shouldSend: Bool
        if let lastRequestedOnline = self.lastRequestedOnline {
            shouldSend = lastRequestedOnline != desired
        } else {
            shouldSend = desired || self.baseOnline
        }
        if shouldSend || (desired && self.onlineTimer == nil) {
            self.lastRequestedOnline = desired
            self.updatePresence(desired)
        }
    }

    private func updatePresence(_ isOnline: Bool) {
        let request: Signal<Api.Bool, MTRpcError>
        if isOnline {
            let timer = SignalKitTimer(timeout: 30.0, repeat: false, completion: { [weak self] in
                guard let strongSelf = self else {
                    return
                }
                strongSelf.updatePresence(true)
            }, queue: self.queue)
            self.onlineTimer = timer
            timer.start()
            request = self.network.request(Api.functions.account.updateStatus(offline: .boolFalse))
        } else {
            self.onlineTimer?.invalidate()
            self.onlineTimer = nil
            request = self.network.request(Api.functions.account.updateStatus(offline: .boolTrue))
        }
        self.isPerformingUpdate.set(true)
        self.currentRequestDisposable.set((request
        |> `catch` { _ -> Signal<Api.Bool, NoError> in
            return .single(.boolFalse)
        }
        |> deliverOn(self.queue)).start(completed: { [weak self] in
            guard let strongSelf = self else {
                return
            }
            strongSelf.isPerformingUpdate.set(false)
        }))
    }
}

final class AccountPresenceManager {
    private let queue = Queue()
    private let impl: QueueLocalObject<AccountPresenceManagerImpl>

    init(accountPeerId: PeerId, shouldKeepOnlinePresence: Signal<Bool, NoError>, network: Network) {
        let queue = self.queue
        self.impl = QueueLocalObject(queue: self.queue, generate: {
            return AccountPresenceManagerImpl(queue: queue, accountPeerId: accountPeerId, shouldKeepOnlinePresence: shouldKeepOnlinePresence, network: network)
        })
    }

    func isPerformingUpdate() -> Signal<Bool, NoError> {
        return Signal { subscriber in
            let disposable = MetaDisposable()
            self.impl.with { impl in
                disposable.set(impl.isPerformingUpdate.get().start(next: { value in
                    subscriber.putNext(value)
                }))
            }
            return disposable
        }
    }
}
