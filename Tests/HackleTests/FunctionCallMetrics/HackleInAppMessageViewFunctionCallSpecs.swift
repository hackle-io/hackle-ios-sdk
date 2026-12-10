import Foundation
import Quick
import Nimble
@testable import Hackle

class HackleInAppMessageViewFunctionCallSpecs: QuickSpec {
    override class func spec() {
        var registry: CumulativeMetricRegistry!
        let alignment = InAppMessage.Message.Alignment(vertical: .top, horizontal: .left)

        @MainActor
        func dismissCount(_ view: InAppMessageView) -> Int64 {
            view.dismiss()
            return registry.functionCallCount("HackleInAppMessageView", "dismiss()")
        }

        beforeEach {
            registry = attachFunctionCallRegistry()
        }

        afterEach {
            Metrics.clear()
        }

        it("ModalView dismiss") {
            MainActor.assumeIsolated {
                expect(dismissCount(HackleInAppMessageUI.ModalView(context: InAppMessageEntity.context()))) == 1
            }
        }

        it("close is not recorded") {
            MainActor.assumeIsolated {
                HackleInAppMessageUI.ModalView(context: InAppMessageEntity.context()).close()
                expect(registry.functionCallCount("HackleInAppMessageView", "dismiss()")) == 0
            }
        }

        it("BannerView dismiss") {
            MainActor.assumeIsolated {
                expect(dismissCount(HackleInAppMessageUI.BannerView(context: InAppMessageEntity.context(), alignment: alignment))) == 1
            }
        }

        it("BannerImageView dismiss") {
            MainActor.assumeIsolated {
                expect(dismissCount(HackleInAppMessageUI.BannerImageView(context: InAppMessageEntity.context(), alignment: alignment))) == 1
            }
        }

        it("BottomSheetView dismiss") {
            MainActor.assumeIsolated {
                expect(dismissCount(HackleInAppMessageUI.BottomSheetView(context: InAppMessageEntity.context()))) == 1
            }
        }

        it("HtmlView dismiss") {
            MainActor.assumeIsolated {
                let app = HackleApp(
                    hackleAppCore: MockHackleAppCore(),
                    sdk: Sdk.of(sdkKey: "key", config: HackleConfig.DEFAULT),
                    config: HackleConfig.DEFAULT,
                    hackleInvocator: DefaultHackleInvocator(processor: MockInvocationProcessor()),
                    urlDispatcher: HackleUrlDispatcher(defaultHandler: ApplicationUrlHandler())
                )
                let view = HackleInAppMessageUI.HtmlView(
                    context: InAppMessageEntity.context(),
                    app: app,
                    contentResolverFactory: DefaultInAppMessageHtmlContentResolverFactory(resolvers: [TextInAppMessageHtmlContentResolver()]),
                    bridgeScript: HackleInAppMessageUI.HtmlViewBridgeScript.create(config: HackleConfig.DEFAULT),
                    scheduler: MockScheduler()
                )
                expect(dismissCount(view)) == 1
            }
        }
    }
}
