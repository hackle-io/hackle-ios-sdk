import Foundation
import Quick
import Nimble
@testable import Hackle

class HackleInAppMessageViewFunctionCallSpecs: QuickSpec {
    override class func spec() {
        var registry: CumulativeMetricRegistry!
        let alignment = InAppMessage.Message.Alignment(vertical: .top, horizontal: .left)

        @MainActor
        func closeCount(_ view: InAppMessageView) -> Int64 {
            view.close()
            return registry.functionCallCount("HackleInAppMessageView", "close()")
        }

        beforeEach {
            registry = attachFunctionCallRegistry()
        }

        afterEach {
            Metrics.clear()
        }

        it("ModalView close") {
            MainActor.assumeIsolated {
                expect(closeCount(HackleInAppMessageUI.ModalView(context: InAppMessageEntity.context()))) == 1
            }
        }

        it("ModalView dismiss") {
            MainActor.assumeIsolated {
                HackleInAppMessageUI.ModalView(context: InAppMessageEntity.context()).dismiss()
                expect(registry.functionCallCount("HackleInAppMessageView", "dismiss()", deprecated: "true")) == 1
                expect(registry.functionCallCount("HackleInAppMessageView", "close()")) == 0
            }
        }

        it("closeInternal is not recorded") {
            MainActor.assumeIsolated {
                HackleInAppMessageUI.ModalView(context: InAppMessageEntity.context()).closeInternal()
                expect(registry.functionCallCount("HackleInAppMessageView", "dismiss()", deprecated: "true")) == 0
                expect(registry.functionCallCount("HackleInAppMessageView", "close()")) == 0
            }
        }

        it("BannerView close") {
            MainActor.assumeIsolated {
                expect(closeCount(HackleInAppMessageUI.BannerView(context: InAppMessageEntity.context(), alignment: alignment))) == 1
            }
        }

        it("BannerImageView close") {
            MainActor.assumeIsolated {
                expect(closeCount(HackleInAppMessageUI.BannerImageView(context: InAppMessageEntity.context(), alignment: alignment))) == 1
            }
        }

        it("BottomSheetView close") {
            MainActor.assumeIsolated {
                expect(closeCount(HackleInAppMessageUI.BottomSheetView(context: InAppMessageEntity.context()))) == 1
            }
        }

        it("HtmlView close") {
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
                expect(closeCount(view)) == 1
            }
        }
    }
}
