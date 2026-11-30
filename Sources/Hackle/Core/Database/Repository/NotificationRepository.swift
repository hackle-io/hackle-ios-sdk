import Foundation

protocol NotificationRepository {
    func count(workspaceId: Int64, environmentId: Int64) -> Int
    func save(data: NotificationData, clickData: NotificationClickData, timestamp: Date)
    func getEntities(workspaceId: Int64, environmentId: Int64, limit: Int?) -> [NotificationHistoryEntity]
    func delete(entities: [NotificationHistoryEntity])
}

class DefaultNotificationRepository: NotificationRepository {
    private let sharedDatabase: SharedDatabase
    
    init(sharedDatabase: SharedDatabase) {
        self.sharedDatabase = sharedDatabase
    }
    
    func count(workspaceId: Int64, environmentId: Int64) -> Int {
        let query = 
            "SELECT COUNT(*) FROM \(NotificationHistoryEntity.TABLE_NAME) " +
                "WHERE \(NotificationHistoryEntity.WORKSPACE_ID_COLUMN_NAME) = \(workspaceId) AND " +
                    "\(NotificationHistoryEntity.ENVIRONMENT_ID_COLUMN_NAME) = \(environmentId)"
        do {
            return try sharedDatabase.execute { database -> Int in
                try database.queryForInt(sql: query)
            }
        } catch {
            Log.error("Failed to count notifications: \(error)")
            return 0
        }
    }
    
    func save(data: NotificationData, clickData: NotificationClickData, timestamp: Date) {
        do {
            let query =
                "INSERT INTO \(NotificationHistoryEntity.TABLE_NAME) (" +
                    "\(NotificationHistoryEntity.WORKSPACE_ID_COLUMN_NAME)," +
                    "\(NotificationHistoryEntity.ENVIRONMENT_ID_COLUMN_NAME)," +
                    "\(NotificationHistoryEntity.PUSH_MESSAGE_ID_COLUMN_NAME)," +
                    "\(NotificationHistoryEntity.PUSH_MESSAGE_KEY_COLUMN_NAME)," +
                    "\(NotificationHistoryEntity.PUSH_MESSAGE_EXECUTION_ID_COLUMN_NAME)," +
                    "\(NotificationHistoryEntity.PUSH_MESSAGE_DELIVERY_ID_COLUMN_NAME)," +
                    "\(NotificationHistoryEntity.TIMESTAMP_COLUMN_NAME)," +
                    "\(NotificationHistoryEntity.JOURNEY_ID_COLUMN_NAME)," +
                    "\(NotificationHistoryEntity.JOURNEY_KEY_COLUMN_NAME)," +
                    "\(NotificationHistoryEntity.JOURNEY_NODE_ID_COLUMN_NAME)," +
                    "\(NotificationHistoryEntity.CAMPAIGN_TYPE_COLUMN_NAME)," +
                    "\(NotificationHistoryEntity.CLICK_AREA_COLUMN_NAME)," +
                    "\(NotificationHistoryEntity.CLICK_ACTION_COLUMN_NAME)," +
                    "\(NotificationHistoryEntity.CLICK_VALUE_COLUMN_NAME)," +
                    "\(NotificationHistoryEntity.BUTTON_TYPE_COLUMN_NAME)," +
                    "\(NotificationHistoryEntity.DEBUG_COLUMN_NAME)" +
                ") VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
            
            try sharedDatabase.execute { database in
                try database.statement(sql: query)
                    .use { statement in
                        try statement.bindInt(index: 1, value: data.workspaceId)
                        try statement.bindInt(index: 2, value: data.environmentId)
                        try statement.bindInt(index: 3, value: data.pushMessageId)
                        try statement.bindInt(index: 4, value: data.pushMessageKey)
                        try statement.bindInt(index: 5, value: data.pushMessageExecutionId)
                        try statement.bindInt(index: 6, value: data.pushMessageDeliveryId)
                        try statement.bindDouble(index: 7, value: timestamp.timeIntervalSince1970)
                        try statement.bindInt(index: 8, value: data.journeyId)
                        try statement.bindInt(index: 9, value: data.journeyKey)
                        try statement.bindInt(index: 10, value: data.journeyNodeId)
                        try statement.bindString(index: 11, value: data.campaignType)
                        try statement.bindString(index: 12, value: clickData.clickArea.rawValue)
                        try statement.bindString(index: 13, value: clickData.clickAction.rawValue)
                        try statement.bindString(index: 14, value: clickData.link)
                        try statement.bindString(index: 15, value: clickData.buttonType)
                        try statement.bindBool(index: 16, value: data.debug)
                        try statement.execute()
                    }
            }
        } catch {
            Log.error("Failed to save notification: \(error)")
        }
    }
    
    func getEntities(workspaceId: Int64, environmentId: Int64, limit: Int? = nil) -> [NotificationHistoryEntity] {
        var query =
            "SELECT * FROM \(NotificationHistoryEntity.TABLE_NAME) " +
                "WHERE \(NotificationHistoryEntity.WORKSPACE_ID_COLUMN_NAME) = \(workspaceId) AND " +
                    "\(NotificationHistoryEntity.ENVIRONMENT_ID_COLUMN_NAME) = \(environmentId)"
        if let limit = limit {
            query.append(" LIMIT \(limit)")
        }
        
        do {
            return try sharedDatabase.execute { database -> [NotificationHistoryEntity] in
                try database.query(sql: query)
                    .use { cursor in
                        var entities = [NotificationHistoryEntity]()
                        while cursor.moveToNext() {
                            let entity = NotificationHistoryEntity.from(cursor: cursor)
                            entities.append(entity)
                        }
                        return entities
                    }
            }
        } catch {
            Log.error("Failed to get notifications: \(error)")
            return []
        }
    }
    
    func delete(entities: [NotificationHistoryEntity]) {
        let ids = entities.map { entity in String(entity.historyId) }
            .joined(separator: ",")
        let query = 
            "DELETE FROM \(NotificationHistoryEntity.TABLE_NAME) " +
                "WHERE \(NotificationHistoryEntity.HISTORY_ID_COLUMN_NAME) IN (\(ids))"
        
        do {
            try sharedDatabase.execute { database in
                try database.execute(sql: query)
            }
        } catch {
            Log.error("Failed to delete notifications: \(error)")
        }
    }
}
