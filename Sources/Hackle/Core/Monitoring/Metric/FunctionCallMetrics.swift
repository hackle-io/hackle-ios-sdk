import Foundation

enum FunctionVisibility: String {
    case `public` = "public"
    case `internal` = "internal"
}

enum FunctionCallMetrics {

    static func record(_ className: String, _ function: String, visibility: FunctionVisibility = .public, async isAsync: Bool = false, deprecated: Bool = false) {
        let tags = [
            "class": className,
            "function": function,
            "visibility": visibility.rawValue,
            "async": isAsync ? "true" : "false",
            "deprecated": deprecated ? "true" : "false"
        ]
        Metrics.counter(name: "function.call", tags: tags).increment()
    }
}
