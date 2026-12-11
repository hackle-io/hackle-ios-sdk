import Foundation
@testable import Hackle

func attachFunctionCallRegistry() -> CumulativeMetricRegistry {
    Metrics.clear()
    let registry = CumulativeMetricRegistry()
    Metrics.addRegistry(registry: registry)
    return registry
}

extension CumulativeMetricRegistry {
    func functionCallCount(_ className: String, _ function: String, async: String = "false", deprecated: String = "false") -> Int64 {
        counter(name: "function.call", tags: [
            "class": className,
            "function": function,
            "visibility": "public",
            "async": async,
            "deprecated": deprecated
        ]).count()
    }
}
