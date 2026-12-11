import Foundation
import Quick
import Nimble
@testable import Hackle

class FunctionCallMetricsSpecs: QuickSpec {
    override class func spec() {

        func tags(function: String, deprecated: String = "false", async: String = "false", visibility: String = "public") -> [String: String] {
            [
                "class": "HackleApp",
                "function": function,
                "visibility": visibility,
                "deprecated": deprecated,
                "async": async
            ]
        }

        func attachRegistry() -> CumulativeMetricRegistry {
            Metrics.clear()
            let registry = CumulativeMetricRegistry()
            Metrics.addRegistry(registry: registry)
            return registry
        }

        afterEach {
            Metrics.clear()
        }

        it("record_increments_counter_with_five_tags") {
            let registry = attachRegistry()
            FunctionCallMetrics.record("HackleApp", "variation(experimentKey)")

            let counter = registry.counter(name: "function.call", tags: tags(function: "variation(experimentKey)"))
            expect(counter.count()) == 1
        }

        it("record_deprecated_true_is_string_true") {
            let registry = attachRegistry()
            FunctionCallMetrics.record("HackleApp", "setUserProperty(key,value)", deprecated: true)

            let counter = registry.counter(name: "function.call", tags: tags(function: "setUserProperty(key,value)", deprecated: "true"))
            expect(counter.count()) == 1
        }

        it("record_async_true_is_string_true_and_separate_counter") {
            let registry = attachRegistry()
            FunctionCallMetrics.record("HackleApp", "setUser(user)")
            FunctionCallMetrics.record("HackleApp", "setUser(user)", async: true)
            FunctionCallMetrics.record("HackleApp", "setUser(user)", async: true)

            expect(registry.counter(name: "function.call", tags: tags(function: "setUser(user)", async: "false")).count()) == 1
            expect(registry.counter(name: "function.call", tags: tags(function: "setUser(user)", async: "true")).count()) == 2
        }

        it("record_visibility_is_raw_value") {
            let registry = attachRegistry()
            FunctionCallMetrics.record("HackleApp", "close()", visibility: .internal)

            expect(registry.counter(name: "function.call", tags: tags(function: "close()", visibility: "internal")).count()) == 1
            expect(registry.counter(name: "function.call", tags: tags(function: "close()", visibility: "public")).count()) == 0
        }

        it("record_concurrent_with_registry_add_and_clear") {
            let recordQueue = DispatchQueue.concurrent()
            let registryQueue = DispatchQueue.concurrent()

            recordQueue.async {
                DispatchQueue.concurrentPerform(iterations: 1000) { it in
                    FunctionCallMetrics.record("HackleApp", "function\(it % 50)()")
                }
            }
            registryQueue.async {
                for _ in 0..<100 {
                    Metrics.addRegistry(registry: CumulativeMetricRegistry())
                    Metrics.clear()
                }
            }

            recordQueue.await()
            registryQueue.await()

            let registry = attachRegistry()
            FunctionCallMetrics.record("HackleApp", "function0()")
            expect(registry.counter(name: "function.call", tags: tags(function: "function0()")).count()) == 1
        }

        it("record_concurrent_calls_are_all_counted") {
            let registry = attachRegistry()
            DispatchQueue.concurrentPerform(iterations: 1000) { _ in
                FunctionCallMetrics.record("HackleApp", "track(eventKey)")
            }

            let counter = registry.counter(name: "function.call", tags: tags(function: "track(eventKey)"))
            expect(counter.count()) == 1000
        }
    }
}
