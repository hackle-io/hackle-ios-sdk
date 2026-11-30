import Foundation

final class NotificationData: Sendable {
    let imageUrl: String?
    let categoryId: String?
    let buttonTitles: [String]

    init(imageUrl: String?, categoryId: String? = nil, buttonTitles: [String] = []) {
        self.imageUrl = imageUrl
        self.categoryId = categoryId
        self.buttonTitles = buttonTitles
    }
}

extension NotificationData {
    static let KEY_HACKLE = "hackle"
    static let KEY_WORKSPACE_ID = "workspaceId"
    static let KEY_ENVIRONMENT_ID = "environmentId"
    static let KEY_IMAGE_URL = "imageUrl"
    static let KEY_BUTTONS = "buttons"
    static let KEY_CATEGORY_ID = "categoryId"
    static let KEY_ITEMS = "items"
    static let KEY_TITLE = "title"
    static let KEY_CLICK_ACTION = "clickAction"

    static func from(data: [AnyHashable: Any]) -> NotificationData? {
        guard let hackle = data[KEY_HACKLE] as? [AnyHashable: Any] else {
            return nil
        }
        guard hackle[KEY_WORKSPACE_ID].asIntOrNil() != nil,
              hackle[KEY_ENVIRONMENT_ID].asIntOrNil() != nil else {
            return nil
        }
        let buttons = hackle[KEY_BUTTONS] as? [AnyHashable: Any]
        return NotificationData(
            imageUrl: hackle[KEY_IMAGE_URL] as? String,
            categoryId: buttons?[KEY_CATEGORY_ID] as? String,
            buttonTitles: buttonTitles(buttons)
        )
    }

    private static func buttonTitles(_ buttons: [AnyHashable: Any]?) -> [String] {
        guard let items = buttons?[KEY_ITEMS] as? [Any] else {
            return []
        }
        return items.compactMap { parseButtonTitle($0) }
    }

    private static func parseButtonTitle(_ value: Any?) -> String? {
        guard let item = value as? [AnyHashable: Any],
              let title = item[KEY_TITLE] as? String,
              let rawValue = item[KEY_CLICK_ACTION] as? String,
              NotificationClickAction(rawValue: rawValue) != nil else {
            return nil
        }
        return title
    }
}
