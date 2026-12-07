import Foundation
import Quick
import Nimble
import MockingKit
@testable import Hackle

class HackleRemoteConfigFunctionCallSpecs: QuickSpec {
    override class func spec() {
        var registry: CumulativeMetricRegistry!
        var sut: DefaultRemoteConfig!

        beforeEach {
            registry = attachFunctionCallRegistry()
            let core = MockHackleAppCore()
            every(core.remoteConfigRef).returns(RemoteConfigDecision(value: HackleValue(value: "v"), reason: ""))
            sut = DefaultRemoteConfig(hackleAppCore: core)
        }

        afterEach {
            Metrics.clear()
        }

        it("getString") {
            _ = sut.getString(forKey: "k", defaultValue: "d")
            expect(registry.functionCallCount("HackleRemoteConfig", "getString(forKey,defaultValue)")) == 1
        }

        it("getInt") {
            _ = sut.getInt(forKey: "k", defaultValue: 0)
            expect(registry.functionCallCount("HackleRemoteConfig", "getInt(forKey,defaultValue)")) == 1
        }

        it("getDouble") {
            _ = sut.getDouble(forKey: "k", defaultValue: 0)
            expect(registry.functionCallCount("HackleRemoteConfig", "getDouble(forKey,defaultValue)")) == 1
        }

        it("getBool") {
            _ = sut.getBool(forKey: "k", defaultValue: false)
            expect(registry.functionCallCount("HackleRemoteConfig", "getBool(forKey,defaultValue)")) == 1
        }
    }
}
