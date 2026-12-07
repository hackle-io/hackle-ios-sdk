import Foundation

enum FunctionVisibility: String {
    case `public` = "public"
    case `internal` = "internal"
}

enum FunctionCallMetrics {

    static func record(_ className: String, _ function: String, deprecated: Bool = false, async isAsync: Bool = false, visibility: FunctionVisibility = .public) {
        let tags = [
            "class": className,
            "function": function,
            "visibility": visibility.rawValue,
            "deprecated": deprecated ? "true" : "false",
            "async": isAsync ? "true" : "false"
        ]
        Metrics.counter(name: "function.call", tags: tags).increment()
    }
}
