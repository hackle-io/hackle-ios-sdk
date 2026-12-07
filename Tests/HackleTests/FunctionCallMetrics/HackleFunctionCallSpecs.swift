import Foundation
import UserNotifications
import Quick
import Nimble
@testable import Hackle

private let sdkKey = "function_call_test"
private let config = HackleConfig.builder()
    .sdkUrl(URL(string: "http://localhost")!)
    .eventUrl(URL(string: "http://localhost")!)
    .monitoringUrl(URL(string: "http://localhost")!)
    .build()

// 테스트 프로세스에서는 UNUserNotificationCenter.current()를 쓸 수 없다. center는 쓰이지 않으므로 빈 인스턴스를 넘긴다.
private let center = class_createInstance(UNUserNotificationCenter.self, 0) as! UNUserNotificationCenter

// UNNotification은 직접 만들 수 없어 빈 아카이브로 생성한 뒤 필요한 값만 채운다.
private func emptyCoder() -> NSCoder {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    archiver.finishEncoding()
    let unarchiver = try! NSKeyedUnarchiver(forReadingFrom: archiver.encodedData)
    unarchiver.requiresSecureCoding = false
    return unarchiver
}

private func makeNotification() -> UNNotification {
    let notification = UNNotification(coder: emptyCoder())!
    notification.setValue(UNNotificationRequest(identifier: "id", content: UNNotificationContent(), trigger: nil), forKey: "request")
    return notification
}

private func makeNotificationResponse() -> UNNotificationResponse {
    let response = UNNotificationResponse(coder: emptyCoder())!
    response.setValue(makeNotification(), forKey: "notification")
    response.setValue(UNNotificationDefaultActionIdentifier, forKey: "actionIdentifier")
    return response
}

class HackleFunctionCallSpecs: QuickSpec {
    override class func spec() {
        var registry: CumulativeMetricRegistry!

        func count(_ function: String, deprecated: String = "false") -> Int64 {
            registry.functionCallCount("Hackle", function, deprecated: deprecated)
        }

        beforeEach {
            // 첫 initialize만 앱을 만든다. 이후 호출은 이미 만든 앱을 그대로 쓴다.
            waitUntil(timeout: .seconds(10)) { done in
                Hackle.initialize(sdkKey: sdkKey, config: config) { done() }
            }
            registry = attachFunctionCallRegistry()
        }

        afterEach {
            Metrics.clear()
        }

        it("initialize(sdkKey,config)") {
            Hackle.initialize(sdkKey: sdkKey, config: config)
            expect(count("initialize(sdkKey,config)")) == 1
        }

        it("initialize(sdkKey,config) with completion") {
            Hackle.initialize(sdkKey: sdkKey, config: config) {}
            expect(count("initialize(sdkKey,config)")) == 1
        }

        it("initialize(sdkKey,user,config)") {
            Hackle.initialize(sdkKey: sdkKey, user: nil, config: config)
            // completion 오버로드로 위임하면서 같은 태그로 한 번 더 기록된다.
            expect(count("initialize(sdkKey,user,config)")) == 2
        }

        it("initialize(sdkKey,user,config) with completion") {
            Hackle.initialize(sdkKey: sdkKey, user: nil, config: config) {}
            expect(count("initialize(sdkKey,user,config)")) == 1
        }

        it("setPushToken") {
            Hackle.setPushToken(Data([1, 2]))
            expect(count("setPushToken(deviceToken)")) == 1
        }

        it("userNotificationCenter willPresent") {
            _ = Hackle.userNotificationCenter(center: center, willPresent: makeNotification()) { _ in }
            expect(count("userNotificationCenter(center,willPresent)")) == 1
        }

        it("handleNotification") {
            _ = Hackle.handleNotification(response: makeNotificationResponse())
            expect(count("handleNotification(response,handleAction)")) == 1
        }

        it("deprecated userNotificationCenter didReceive") {
            _ = Hackle.userNotificationCenter(center: center, didReceive: makeNotificationResponse()) {}
            expect(count("userNotificationCenter(center,didReceive)", deprecated: "true")) == 1
        }

        it("setDelegate") {
            Hackle.setDelegate(nil)
            expect(count("setDelegate(delegate)")) == 1
        }
    }
}

class HackleAsyncFunctionCallSpecs: AsyncSpec {
    override class func spec() {
        var registry: CumulativeMetricRegistry!

        func count(_ function: String) -> Int64 {
            registry.functionCallCount("Hackle", function, async: "true")
        }

        beforeEach {
            await Hackle.initialize(sdkKey: sdkKey, config: config)
            registry = attachFunctionCallRegistry()
        }

        afterEach {
            Metrics.clear()
        }

        it("initialize(sdkKey)") {
            await Hackle.initialize(sdkKey: sdkKey)
            expect(count("initialize(sdkKey)")) == 1
        }

        it("initialize(sdkKey,user)") {
            await Hackle.initialize(sdkKey: sdkKey, user: nil)
            expect(count("initialize(sdkKey,user)")) == 1
        }

        it("initialize(sdkKey,config)") {
            await Hackle.initialize(sdkKey: sdkKey, config: config)
            expect(count("initialize(sdkKey,config)")) == 1
        }

        it("initialize(sdkKey,user,config)") {
            await Hackle.initialize(sdkKey: sdkKey, user: nil, config: config)
            expect(count("initialize(sdkKey,user,config)")) == 1
        }
    }
}
