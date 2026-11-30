import Foundation
import Quick
import Nimble
import UserNotifications
@testable import Hackle

class NotificationClickDataSpecs: QuickSpec {
    override class func spec() {
        func notificationData(clickAction: String = "DEEP_LINK", link: String? = "myapp://home") -> NotificationData {
            var hackle: [String: Any] = [
                "workspaceId": 1,
                "environmentId": 2,
                "pushMessageId": 10,
                "clickAction": clickAction,
                "buttons": [
                    "categoryId": "hackle_marketing_push_deny",
                    "items": [
                        ["type": "UNSUBSCRIBE", "title": "수신거부", "clickAction": "DEEP_LINK", "link": "myapp://settings/marketing"],
                        ["title": "열기", "clickAction": "APP_OPEN", "link": "myapp://ignored"]
                    ]
                ]
            ]
            if let link = link {
                hackle["link"] = link
            }
            return NotificationData.from(data: ["hackle": hackle])!
        }

        describe("button click") {
            it("uses the tapped button") {
                let result = NotificationClickData.from(data: notificationData(), actionIdentifier: "hackle_action_0")!

                expect(result.clickArea) == NotificationClickArea.button
                expect(result.clickAction) == NotificationClickAction.deepLink
                expect(result.actionType) == HackleNotificationClickActionType.link
                expect(result.link) == "myapp://settings/marketing"
                expect(result.buttonType) == "UNSUBSCRIBE"
            }
            it("uses an APP_OPEN button") {
                let result = NotificationClickData.from(data: notificationData(), actionIdentifier: "hackle_action_1")!

                expect(result.clickArea) == NotificationClickArea.button
                expect(result.clickAction) == NotificationClickAction.appOpen
                expect(result.actionType) == HackleNotificationClickActionType.appOpen
                expect(result.link).to(beNil())
                expect(result.buttonType).to(beNil())
            }
        }

        describe("message click") {
            it("uses the body action for the default identifier") {
                let result = NotificationClickData.from(data: notificationData(), actionIdentifier: UNNotificationDefaultActionIdentifier)!

                expect(result.clickArea) == NotificationClickArea.message
                expect(result.clickAction) == NotificationClickAction.deepLink
                expect(result.actionType) == HackleNotificationClickActionType.link
                expect(result.link) == "myapp://home"
                expect(result.buttonType).to(beNil())
            }
            it("uses the body action without identifier") {
                let result = NotificationClickData.from(data: notificationData(), actionIdentifier: nil)!

                expect(result.clickArea) == NotificationClickArea.message
                expect(result.link) == "myapp://home"
            }
            it("returns nil link for APP_OPEN body") {
                let result = NotificationClickData.from(data: notificationData(clickAction: "APP_OPEN"), actionIdentifier: nil)!

                expect(result.clickAction) == NotificationClickAction.appOpen
                expect(result.actionType) == HackleNotificationClickActionType.appOpen
                expect(result.link).to(beNil())
            }
            it("falls back to the body action for other identifiers") {
                let identifiers = [
                    "other_action",
                    UNNotificationDismissActionIdentifier
                ]

                for identifier in identifiers {
                    let result = NotificationClickData.from(data: notificationData(), actionIdentifier: identifier)!
                    expect(result.clickArea) == NotificationClickArea.message
                    expect(result.link) == "myapp://home"
                    expect(result.buttonType).to(beNil())
                }
            }
        }

        describe("invalid button click") {
            it("returns nil when the hackle action has no button") {
                let identifiers = [
                    "hackle_action_2",
                    "hackle_action_-1",
                    "hackle_action_x",
                    "hackle_action_"
                ]

                for identifier in identifiers {
                    expect(NotificationClickData.from(data: notificationData(), actionIdentifier: identifier)).to(beNil())
                }
            }
        }
    }
}
