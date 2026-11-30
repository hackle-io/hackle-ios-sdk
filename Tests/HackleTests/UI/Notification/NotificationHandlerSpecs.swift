//
//  NotificationHandlerSpecs.swift
//  Hackle
//
//  Created by sungwoo.yeo on 5/7/25.
//

import Quick
import Nimble
@testable import Hackle
import Foundation
import UIKit

// Mock 객체
class MockNotificationDataReceiver: NotificationDataReceiver {
    var receivedData: NotificationData?
    var receivedClickData: NotificationClickData?
    var receivedTimestamp: Date?
    func onNotificationDataReceived(data: NotificationData, clickData: NotificationClickData, timestamp: Date) {
        receivedData = data
        receivedClickData = clickData
        receivedTimestamp = timestamp
    }
}

// NotificationHandler 테스트
class NotificationHandlerSpecs: QuickSpec {
    override class func spec() {
        describe("NotificationHandler") {
            var handler: NotificationHandler!
            var mockReceiver: MockNotificationDataReceiver!
            var mockUrlHandler: MockUrlHandler!

            beforeEach {
                mockUrlHandler = MockUrlHandler()
                mockUrlHandler.reset()
                let urlDispatcher = HackleUrlDispatcher(defaultHandler: mockUrlHandler)
                let notificationHandler = NotificationHandler(dispatchQueue: DispatchQueue(label: "test.queue"))
                MainActor.assumeIsolated {
                    notificationHandler.setUrlDispatcher(urlDispatcher)
                }
                handler = notificationHandler
                mockReceiver = MockNotificationDataReceiver()
                handler.setNotificationDataReceiver(receiver: mockReceiver)
            }

            it("trackPushClickEvent가 receiver.onNotificationDataReceived를 호출한다") {
                let testData = mockNotificationData()
                let testClickData = mockClickData()
                let testTimestamp = Date()

                handler.trackPushClickEvent(notificationData: testData, clickData: testClickData, timestamp: testTimestamp)

                expect(mockReceiver.receivedData?.pushMessageId).to(equal(1))
                expect(mockReceiver.receivedClickData).to(beIdenticalTo(testClickData))
                expect(mockReceiver.receivedTimestamp).to(equal(testTimestamp))
            }

            it("handlePushClickAction이 deepLink이고 https scheme이면 urlHandler.open을 호출한다") {
                let testData = mockClickData(
                    clickAction: .deepLink,
                    link: "https://www.hackle.io"
                )

                handler.handlePushClickAction(clickData: testData)

                // toEventually로 비동기 Task 완료 대기
                expect(mockUrlHandler.openCallCount).toEventually(equal(1), timeout: .seconds(5))
                expect(mockUrlHandler.lastOpenedUrl?.absoluteString).to(equal("https://www.hackle.io"))
            }

            it("handlePushClickAction이 deepLink이고 custom scheme이면 urlHandler.open을 호출한다") {
                let testData = mockClickData(
                    clickAction: .deepLink,
                    link: "hackleapp://www.hackle.io"
                )

                handler.handlePushClickAction(clickData: testData)

                // toEventually로 비동기 Task 완료 대기
                expect(mockUrlHandler.openCallCount).toEventually(equal(1), timeout: .seconds(5))
                expect(mockUrlHandler.lastOpenedUrl?.absoluteString).to(equal("hackleapp://www.hackle.io"))
            }

            it("handlePushClickAction이 appOpen일 때 urlHandler.open을 호출하지 않는다") {
                let testData = mockClickData(
                    clickAction: .appOpen,
                    link: ""
                )

                handler.handlePushClickAction(clickData: testData)

                // 비동기 작업이 실행될 시간을 준 후 호출되지 않음을 확인
                RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.1))
                expect(mockUrlHandler.openCallCount).to(equal(0))
            }

            it("handlePushClickAction에서 link가 비어있으면 urlHandler.open을 호출하지 않는다") {
                let testData = mockClickData(
                    clickAction: .deepLink,
                    link: ""
                )

                handler.handlePushClickAction(clickData: testData)

                // 비동기 작업이 실행될 시간을 준 후 호출되지 않음을 확인
                RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.1))
                expect(mockUrlHandler.openCallCount).to(equal(0))
            }
            
            it("delegate가 있으면 deepLink 클릭 시 delegate만 호출한다") {
                let delegate = MockHackleDelegate()
                let delegateHandler = NotificationHandler(dispatchQueue: DispatchQueue(label: "test.delegate.queue"))
                let urlDispatcher = HackleUrlDispatcher(defaultHandler: DelegateUrlHandler(delegate: delegate))
                MainActor.assumeIsolated {
                    delegateHandler.setUrlDispatcher(urlDispatcher)
                }

                delegateHandler.handlePushClickAction(
                    clickData: mockClickData(clickAction: .deepLink, link: "myapp://home")
                )

                expect(delegate.contexts.count).toEventually(equal(1), timeout: .seconds(5))
                expect(delegate.contexts[0].url.absoluteString).to(equal("myapp://home"))
                expect(delegate.contexts[0].channel).to(equal(.push))
            }

            it("delegate가 있어도 appOpen이면 호출하지 않는다") {
                let delegate = MockHackleDelegate()
                let delegateHandler = NotificationHandler(dispatchQueue: DispatchQueue(label: "test.delegate.appopen.queue"))
                let urlDispatcher = HackleUrlDispatcher(defaultHandler: DelegateUrlHandler(delegate: delegate))
                MainActor.assumeIsolated {
                    delegateHandler.setUrlDispatcher(urlDispatcher)
                }

                delegateHandler.handlePushClickAction(
                    clickData: mockClickData(clickAction: .appOpen, link: "")
                )

                RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.1))
                expect(delegate.contexts.isEmpty).to(beTrue())
            }

            func mockClickData(
                clickAction: NotificationClickAction = .appOpen,
                link: String = ""
            ) -> NotificationClickData {
                .from(data: mockNotificationData(clickAction: clickAction, link: link), actionIdentifier: nil)!
            }

            func mockNotificationData(
                clickAction: NotificationClickAction = .appOpen,
                link: String = ""
            ) -> NotificationData {
                NotificationData(
                    workspaceId: 123,
                    environmentId: 456,
                    pushMessageId: 1,
                    pushMessageKey: 2,
                    pushMessageExecutionId: 3,
                    pushMessageDeliveryId: 4,
                    showForeground: true,
                    imageUrl: nil,
                    clickAction: clickAction,
                    link: link,
                    journeyId: nil,
                    journeyKey: nil,
                    journeyNodeId: nil,
                    campaignType: "JOURNEY",
                    debug: true
                )
            }
        }
    }
}
