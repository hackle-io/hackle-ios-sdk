import Foundation

final class NotificationClickData: HackleNotification, Sendable {
    let clickArea: NotificationClickArea
    let clickAction: NotificationClickAction
    let buttonType: String?

    var actionType: HackleNotificationClickActionType {
        switch clickAction {
        case .appOpen:
            return .appOpen
        case .deepLink:
            return .link
        }
    }

    var link: String? {
        switch clickAction {
        case .appOpen:
            return nil
        case .deepLink:
            return _link
        }
    }

    private let _link: String?

    private init(
        clickArea: NotificationClickArea,
        clickAction: NotificationClickAction,
        link: String?,
        buttonType: String?
    ) {
        self.clickArea = clickArea
        self.clickAction = clickAction
        self._link = link
        self.buttonType = buttonType
    }
}

extension NotificationClickData {
    static let ACTION_IDENTIFIER_PREFIX = "hackle_action_"

    static func from(data: NotificationData, actionIdentifier: String?) -> NotificationClickData? {
        guard let actionIdentifier, actionIdentifier.hasPrefix(ACTION_IDENTIFIER_PREFIX) else {
            return NotificationClickData(
                clickArea: .message,
                clickAction: data.clickAction,
                link: data.link,
                buttonType: nil
            )
        }
        guard let index = Int(actionIdentifier.dropFirst(ACTION_IDENTIFIER_PREFIX.count)),
              data.buttons.indices.contains(index) else {
            return nil
        }
        let button = data.buttons[index]
        return NotificationClickData(
            clickArea: .button,
            clickAction: button.clickAction,
            link: button.link,
            buttonType: button.type
        )
    }
}
