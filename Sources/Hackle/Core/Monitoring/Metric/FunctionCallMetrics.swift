import Foundation

enum FunctionCallMetrics {

    static func record(_ className: String, _ function: String, deprecated: Bool = false, async isAsync: Bool = false) {
        let tags = [
            "class": className,
            "function": function,
            "visibility": "public",
            "deprecated": deprecated ? "true" : "false",
            "async": isAsync ? "true" : "false"
        ]
        Metrics.counter(name: "function.call", tags: tags).increment()
    }
}
