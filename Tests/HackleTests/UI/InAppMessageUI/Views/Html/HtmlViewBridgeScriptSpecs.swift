import Foundation
@testable import Hackle
import Nimble
import Quick

class HtmlViewBridgeScriptSpecs: QuickSpec {
    override class func spec() {
        typealias BridgeScript = HackleInAppMessageUI.HtmlViewBridgeScript
        typealias Loader = HackleInAppMessageUI.WebViewResourceLoader

        describe("javascriptSdkResource") {
            it("check fileName") {
                expect(BridgeScript.javascriptSdkResource).to(equal("hackle-javascript-sdk-\(BridgeScript.javascriptSdkVersion).min.js"))
            }

            it("check script") {
                let fileURL = URL(fileURLWithPath: BridgeScript.javascriptSdkResource)
                let name = fileURL.deletingPathExtension().lastPathComponent
                let ext = fileURL.pathExtension

                let bundleURL = HackleInternalResources.bundle.url(forResource: name, withExtension: ext)
                expect(bundleURL).toNot(beNil())
                let script = try! String(contentsOf: bundleURL!, encoding: .utf8)

                // Check Javascript SDK Version
                expect(script).to(contain(BridgeScript.javascriptSdkVersion))

                // Check bridge function
                expect(script).to(contain(BridgeScript.bridgeFunctionName))

                // Check InvocationCommand
                InvocationCommand.allCases
                    .filter { ![.setCurrentScreen, .updateSubscriptions, .setEmail, .unsetEmail].contains($0) } // Not supported yet
                    .forEach {
                        expect(script).to(contain($0.rawValue))
                    }
            }

            it("check Bundle") {
                let fileURL = URL(fileURLWithPath: BridgeScript.javascriptSdkResource)
                let name = fileURL.deletingPathExtension().lastPathComponent
                let ext = fileURL.pathExtension

                let bundleURL = HackleInternalResources.bundle.url(forResource: name, withExtension: ext)
                expect(bundleURL).toNot(beNil())
            }
        }

        describe("bridgeFunctionName") {
            it("check functionName") {
                expect(BridgeScript.bridgeFunctionName).to(equal("setAppWebViewInAppMessageBridge"))
            }
        }

        describe("create") {
            it("default") {
                let expectedURL = Loader.resourceURL(fileName: BridgeScript.javascriptSdkResource).absoluteString
                let sut = BridgeScript.create(config: .DEFAULT)
                expect(sut.source).to(contain(expectedURL))
            }

            it("custom") {
                let expectedDefaultUrl = Loader.resourceURL(fileName: BridgeScript.javascriptSdkResource).absoluteString
                let customURL = "https://cdn.example.com/custom-sdk.js"
                let builder = HackleConfigBuilder()
                builder.extra["$javascript_sdk_url"] = customURL
                let config = builder.build()

                let sut = BridgeScript.create(config: config)

                expect(sut.source).to(contain(customURL))
                expect(sut.source).toNot(contain(expectedDefaultUrl))
            }
        }

        it("check inject source") {
            let sut = BridgeScript.create(config: .DEFAULT)
            let source = sut.source

            expect(source).to(contain("document.createElement('script')"))
            expect(source).to(contain("Hackle.\(BridgeScript.bridgeFunctionName)()"))
            expect(source).to(contain("document.head.appendChild(s)"))
        }
    }
}
