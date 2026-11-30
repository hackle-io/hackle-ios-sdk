import Foundation

protocol NotificationManager: NotificationDataReceiver {
    func flush()
}

class DefaultNotificationManager: NotificationManager, @unchecked Sendable {
    private static let DEFAULT_FLUSH_BATCH_SIZE = 5

    private let core: HackleCore
    private let coreQueue: DispatchQueue
    private let workspaceManager: WorkspaceManager
    private let userManager: UserManager
    private let repository: NotificationRepository

    private let flushing: AtomicReference<Bool> = AtomicReference(value: false)

    init(
        core: HackleCore,
        coreQueue: DispatchQueue,
        workspaceManager: WorkspaceManager,
        userManager: UserManager,
        repository: NotificationRepository
    ) {
        self.core = core
        self.workspaceManager = workspaceManager
        self.userManager = userManager
        self.repository = repository
        self.coreQueue = coreQueue
    }

    func flush() {
        coreQueue.async {
            self.flushInternal()
        }
    }

    private func flushInternal(
        batchSize: Int = DefaultNotificationManager.DEFAULT_FLUSH_BATCH_SIZE
    ) {
        if (flushing.getAndSet(newValue: true)) {
            return
        }

        defer {
            flushing.set(newValue: false)
        }

        guard let metadata = workspaceManager.metadata() else {
            Log.info("Workspace data is empty when notification data is flushing.")
            return
        }

        let user = userManager.currentUser
        let totalCount = repository.count(
            workspaceId: metadata.id,
            environmentId: metadata.environmentId
        )
        if (totalCount <= 0) {
            Log.info("Notification data is empty.")
            return
        }

        let loop = Int(ceil(Double(totalCount) / Double(batchSize)))
        Log.info("Notification data: \(totalCount)")

        for _ in 0...loop {
            let notifications = repository.getEntities(
                workspaceId: metadata.id,
                environmentId: metadata.environmentId,
                limit: batchSize
            )

            if (notifications.isEmpty) {
                Log.debug("Notification data is empty in loop.")
                break
            }

            for notification in notifications {
                track(
                    event: pushClickEvent(entity: notification),
                    user: user,
                    timestamp: notification.timestamp
                )
                Log.debug("Notification data[\(notification.historyId)] successfully processed.")
            }

            repository.delete(entities: notifications)
            Log.info("Flushed notification data: \(notifications.count) items")
        }

        Log.info("Finished notification data flush task.")
    }

    func onNotificationDataReceived(data: NotificationData, clickData: NotificationClickData, timestamp: Date) {
        let metadata = workspaceManager.metadata()
        if let metadata = metadata,
           metadata.id == data.workspaceId,
           metadata.environmentId == data.environmentId {
            track(event: pushClickEvent(data: data, clickData: clickData), user: userManager.currentUser, timestamp: timestamp)
        } else {
            if metadata == nil {
                Log.debug("Workspace data is empty.")
            } else {
                Log.info(
                    "Current environment(\(String(describing: metadata?.id)):\(String(describing: metadata?.environmentId))) is not same as notification environment(\(data.workspaceId):\(data.environmentId))."
                )
            }

            saveInLocal(data: data, clickData: clickData, timestamp: timestamp)
        }
    }

    private func saveInLocal(data: NotificationData, clickData: NotificationClickData, timestamp: Date) {
        coreQueue.async {
            self.repository.save(data: data, clickData: clickData, timestamp: timestamp)
            Log.info("Saved notification data: \(String(describing: data.pushMessageId))[\(timestamp)]")
        }
    }

    private func pushClickEvent(data: NotificationData, clickData: NotificationClickData) -> Event {
        return Event.builder("$push_click")
            .property("push_message_id", data.pushMessageId)
            .property("push_message_key", data.pushMessageKey)
            .property("push_message_execution_id", data.pushMessageExecutionId)
            .property("push_message_delivery_id", data.pushMessageDeliveryId)
            .property("journey_id", data.journeyId)
            .property("journey_key", data.journeyKey)
            .property("journey_node_id", data.journeyNodeId)
            .property("campaign_type", data.campaignType)
            .property("push_message_click_area", clickData.clickArea.rawValue)
            .property("push_message_click_action", clickData.clickAction.rawValue)
            .property("push_message_click_value", clickData.link)
            .property("push_message_button_type", clickData.buttonType)
            .property("debug", data.debug)
            .build()
    }

    private func pushClickEvent(entity: NotificationHistoryEntity) -> Event {
        return Event.builder("$push_click")
            .property("push_message_id", entity.pushMessageId)
            .property("push_message_key", entity.pushMessageKey)
            .property("push_message_execution_id", entity.pushMessageExecutionId)
            .property("push_message_delivery_id", entity.pushMessageDeliveryId)
            .property("journey_id", entity.journeyId)
            .property("journey_key", entity.journeyKey)
            .property("journey_node_id", entity.journeyNodeId)
            .property("campaign_type", entity.campaignType)
            .property("push_message_click_area", entity.clickArea)
            .property("push_message_click_action", entity.clickAction)
            .property("push_message_click_value", entity.clickValue)
            .property("push_message_button_type", entity.buttonType)
            .property("debug", entity.debug)
            .build()
    }

    private func track(event: Event, user: User, timestamp: Date) {
        let hackleUser = userManager.hackleUser(user: user)
        core.track(event: event, user: hackleUser, timestamp: timestamp)
        Log.info("Push click event queued.")
    }
}
