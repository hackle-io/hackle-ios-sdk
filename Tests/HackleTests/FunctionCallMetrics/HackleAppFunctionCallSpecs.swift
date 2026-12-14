import Foundation
import WebKit
import Quick
import Nimble
import MockingKit
@testable import Hackle

private func makeApp(_ core: MockHackleAppCore) -> HackleApp {
    every(core.variationDetailRef).returns(Decision.of(experiment: nil, variation: "A", reason: DecisionReason.DEFAULT_RULE))
    every(core.featureFlagDetailRef).returns(FeatureFlagDecision.on(featureFlag: nil, reason: DecisionReason.DEFAULT_RULE))
    return HackleApp(
        hackleAppCore: core,
        sdk: core.sdk,
        config: HackleConfig.DEFAULT,
        hackleInvocator: DefaultHackleInvocator(processor: MockInvocationProcessor()),
        urlDispatcher: HackleUrlDispatcher(defaultHandler: ApplicationUrlHandler())
    )
}

class HackleAppFunctionCallSpecs: QuickSpec {
    override class func spec() {
        var registry: CumulativeMetricRegistry!
        var sut: HackleApp!

        func count(_ function: String, async: String = "false", deprecated: String = "false") -> Int64 {
            registry.functionCallCount("HackleApp", function, async: async, deprecated: deprecated)
        }

        beforeEach {
            registry = attachFunctionCallRegistry()
            sut = makeApp(MockHackleAppCore())
        }

        afterEach {
            Metrics.clear()
        }

        it("inAppMessageDelegate") {
            sut.inAppMessageDelegate = nil
            expect(count("inAppMessageDelegate")) == 1
        }

        it("deviceId") {
            _ = sut.deviceId
            expect(count("deviceId")) == 1
        }

        it("sessionId") {
            _ = sut.sessionId
            expect(count("sessionId")) == 1
        }

        it("user") {
            _ = sut.user
            expect(count("user")) == 1
        }

        it("isOptOutTracking") {
            _ = sut.isOptOutTracking
            expect(count("isOptOutTracking")) == 1
        }

        it("displayedInAppMessageView") {
            MainActor.assumeIsolated { _ = sut.displayedInAppMessageView }
            expect(count("displayedInAppMessageView")) == 1
        }

        it("setOptOutTracking") {
            sut.setOptOutTracking(optOut: true)
            expect(count("setOptOutTracking(optOut)")) == 1
        }

        it("showUserExplorer") {
            sut.showUserExplorer()
            expect(count("showUserExplorer()")) == 1
        }

        it("hideUserExplorer") {
            sut.hideUserExplorer()
            expect(count("hideUserExplorer()")) == 1
        }

        it("setUser with completion") {
            sut.setUser(user: User.builder().id("id").build()) {}
            expect(count("setUser(user)", async: "true")) == 1
        }

        it("setUserId with completion") {
            sut.setUserId(userId: "id") {}
            expect(count("setUserId(userId)", async: "true")) == 1
        }

        it("setDeviceId with completion") {
            sut.setDeviceId(deviceId: "id") {}
            expect(count("setDeviceId(deviceId)", async: "true")) == 1
        }

        it("setUserProperty with completion") {
            sut.setUserProperty(key: "k", value: "v") {}
            expect(count("setUserProperty(key,value)", async: "true", deprecated: "true")) == 1
        }

        it("updateUserProperties with completion") {
            sut.updateUserProperties(operations: PropertyOperations.builder().set("k", "v").build()) {}
            expect(count("updateUserProperties(operations)", async: "true")) == 1
        }

        it("updatePushSubscriptions") {
            sut.updatePushSubscriptions(operations: HackleSubscriptionOperations.builder().build())
            expect(count("updatePushSubscriptions(operations)")) == 1
        }

        it("updateSmsSubscriptions") {
            sut.updateSmsSubscriptions(operations: HackleSubscriptionOperations.builder().build())
            expect(count("updateSmsSubscriptions(operations)")) == 1
        }

        it("updateKakaoSubscriptions") {
            sut.updateKakaoSubscriptions(operations: HackleSubscriptionOperations.builder().build())
            expect(count("updateKakaoSubscriptions(operations)")) == 1
        }

        it("resetUser with completion") {
            sut.resetUser {}
            expect(count("resetUser()", async: "true")) == 1
        }

        it("setPhoneNumber with completion") {
            sut.setPhoneNumber(phoneNumber: "010") {}
            expect(count("setPhoneNumber(phoneNumber)", async: "true")) == 1
        }

        it("unsetPhoneNumber with completion") {
            sut.unsetPhoneNumber {}
            expect(count("unsetPhoneNumber()", async: "true")) == 1
        }

        it("variation") {
            _ = sut.variation(experimentKey: 1)
            expect(count("variation(experimentKey)")) == 1
            expect(count("variationDetail(experimentKey)")) == 0
        }

        it("variationDetail") {
            _ = sut.variationDetail(experimentKey: 1)
            expect(count("variationDetail(experimentKey)")) == 1
        }

        it("allVariationDetails") {
            _ = sut.allVariationDetails()
            expect(count("allVariationDetails()")) == 1
        }

        it("isFeatureOn") {
            _ = sut.isFeatureOn(featureKey: 1)
            expect(count("isFeatureOn(featureKey)")) == 1
            expect(count("featureFlagDetail(featureKey)")) == 0
        }

        it("featureFlagDetail") {
            _ = sut.featureFlagDetail(featureKey: 1)
            expect(count("featureFlagDetail(featureKey)")) == 1
        }

        it("track eventKey") {
            sut.track(eventKey: "e")
            expect(count("track(eventKey)")) == 1
            expect(count("track(event)")) == 0
        }

        it("track event") {
            sut.track(event: Event.builder("e").build())
            expect(count("track(event)")) == 1
        }

        it("setWebViewBridge") {
            MainActor.assumeIsolated { sut.setWebViewBridge(WKWebView()) }
            expect(count("setWebViewBridge(webView,uiDelegate,webViewConfig)")) == 1
        }

        it("setPushToken") {
            sut.setPushToken(Data([1, 2]))
            expect(count("setPushToken(deviceToken)")) == 1
        }

        it("fetch with completion") {
            sut.fetch {}
            expect(count("fetch()", async: "true")) == 1
        }

        it("setCurrentScreen") {
            sut.setCurrentScreen(screen: Screen.builder(name: "s", className: "c").build())
            expect(count("setCurrentScreen(screen)")) == 1
        }

        it("deprecated setUser") {
            sut.setUser(user: User.builder().id("id").build())
            expect(count("setUser(user)", deprecated: "true")) == 1
            expect(count("setUser(user)")) == 0
        }

        it("deprecated setUserId") {
            sut.setUserId(userId: "id")
            expect(count("setUserId(userId)", deprecated: "true")) == 1
        }

        it("deprecated setDeviceId") {
            sut.setDeviceId(deviceId: "id")
            expect(count("setDeviceId(deviceId)", deprecated: "true")) == 1
        }

        it("deprecated setUserProperty") {
            sut.setUserProperty(key: "k", value: "v")
            expect(count("setUserProperty(key,value)", deprecated: "true")) == 1
        }

        it("deprecated updateUserProperties") {
            sut.updateUserProperties(operations: PropertyOperations.builder().set("k", "v").build())
            expect(count("updateUserProperties(operations)", deprecated: "true")) == 1
        }

        it("deprecated resetUser") {
            sut.resetUser()
            expect(count("resetUser()", deprecated: "true")) == 1
        }

        it("deprecated setPhoneNumber") {
            sut.setPhoneNumber(phoneNumber: "010")
            expect(count("setPhoneNumber(phoneNumber)", deprecated: "true")) == 1
        }

        it("deprecated unsetPhoneNumber") {
            sut.unsetPhoneNumber()
            expect(count("unsetPhoneNumber()", deprecated: "true")) == 1
        }

        it("deprecated variation with defaultVariation") {
            _ = sut.variation(experimentKey: 1, defaultVariation: "A")
            expect(count("variation(experimentKey,defaultVariation)", deprecated: "true")) == 1
            expect(count("variation(experimentKey)")) == 0
            expect(count("variationDetail(experimentKey)")) == 0
        }

        it("deprecated variationDetail with defaultVariation") {
            _ = sut.variationDetail(experimentKey: 1, defaultVariation: "A")
            expect(count("variationDetail(experimentKey,defaultVariation)", deprecated: "true")) == 1
        }

        it("deprecated updatePushSubscriptionStatus") {
            sut.updatePushSubscriptionStatus(status: .subscribed)
            expect(count("updatePushSubscriptionStatus(status)", deprecated: "true")) == 1
        }
    }
}

class HackleAppAsyncFunctionCallSpecs: AsyncSpec {
    override class func spec() {
        var registry: CumulativeMetricRegistry!
        var sut: HackleApp!

        func count(_ function: String, deprecated: String = "false") -> Int64 {
            registry.functionCallCount("HackleApp", function, async: "true", deprecated: deprecated)
        }

        beforeEach {
            registry = attachFunctionCallRegistry()
            sut = makeApp(MockHackleAppCore())
        }

        afterEach {
            Metrics.clear()
        }

        it("setUser") {
            await sut.setUser(user: User.builder().id("id").build())
            expect(count("setUser(user)")) == 1
        }

        it("setUserId") {
            await sut.setUserId(userId: "id")
            expect(count("setUserId(userId)")) == 1
        }

        it("setDeviceId") {
            await sut.setDeviceId(deviceId: "id")
            expect(count("setDeviceId(deviceId)")) == 1
        }

        it("setUserProperty") {
            await sut.setUserProperty(key: "k", value: "v")
            expect(count("setUserProperty(key,value)", deprecated: "true")) == 1
        }

        it("updateUserProperties") {
            await sut.updateUserProperties(operations: PropertyOperations.builder().set("k", "v").build())
            expect(count("updateUserProperties(operations)")) == 1
        }

        it("resetUser") {
            await sut.resetUser()
            expect(count("resetUser()")) == 1
        }

        it("setPhoneNumber") {
            await sut.setPhoneNumber(phoneNumber: "010")
            expect(count("setPhoneNumber(phoneNumber)")) == 1
        }

        it("unsetPhoneNumber") {
            await sut.unsetPhoneNumber()
            expect(count("unsetPhoneNumber()")) == 1
        }

        it("fetch") {
            await sut.fetch()
            expect(count("fetch()")) == 1
        }
    }
}
