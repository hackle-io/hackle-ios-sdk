import Foundation

class InAppMessageCloseActionHandler: InAppMessageActionHandler {
    func supports(action: InAppMessage.Action) -> Bool {
        return action.actionType == .close
    }

    func handle(view: InAppMessageView, action: InAppMessage.Action) {
        view.closeInternal()
    }
}

final class InAppMessageLinkActionHandler: InAppMessageActionHandler, Sendable {
    private let urlDispatcher: HackleUrlDispatcher

    init(urlDispatcher: HackleUrlDispatcher) {
        self.urlDispatcher = urlDispatcher
    }

    func supports(action: InAppMessage.Action) -> Bool {
        return action.actionType.shouldLink && !action.actionType.shouldClose
    }

    func handle(view: InAppMessageView, action: InAppMessage.Action) {
        guard let value = action.value, let url = URL(string: value) else {
            Log.error("Invalid url: \(action.value.orNil)")
            return
        }
        guard InAppMessageLinkPolicy.isAllowed(url) else {
            Log.warn("Not allowed url scheme: \(url.scheme.orNil)")
            return
        }
        Task { @MainActor in
            urlDispatcher.open(url: url, channel: .inAppMessage)
        }
    }
}

final class InAppMessageLinkAndCloseHandler: InAppMessageActionHandler, Sendable {
    private let urlDispatcher: HackleUrlDispatcher

    init(urlDispatcher: HackleUrlDispatcher) {
        self.urlDispatcher = urlDispatcher
    }

    func supports(action: InAppMessage.Action) -> Bool {
        return action.actionType.shouldLink && action.actionType.shouldClose
    }

    func handle(view: InAppMessageView, action: InAppMessage.Action) {
        guard let value = action.value, let url = URL(string: value) else {
            Log.error("Invalid url: \(action.value.orNil)")
            return
        }
        view.closeInternal()
        guard InAppMessageLinkPolicy.isAllowed(url) else {
            Log.warn("Not allowed url scheme: \(url.scheme.orNil)")
            return
        }
        Task { @MainActor in
            urlDispatcher.open(url: url, channel: .inAppMessage)
        }
    }
}

class InAppMessageHiddenActionHandler: InAppMessageActionHandler {
    private let clock: Clock
    private let storage: InAppMessageHiddenStorage

    init(clock: Clock, storage: InAppMessageHiddenStorage) {
        self.clock = clock
        self.storage = storage
    }

    func supports(action: InAppMessage.Action) -> Bool {
        return action.actionType == .hidden
    }

    func handle(view: InAppMessageView, action: InAppMessage.Action) {
        if view.context.decisionReason == DecisionReason.OVERRIDDEN {
            view.closeInternal()
            return
        }

        let expireAt = clock.now() + action.hiddenTimeInterval
        storage.put(inAppMessage: view.context.inAppMessage, expireAt: expireAt)
        view.closeInternal()
    }
}
