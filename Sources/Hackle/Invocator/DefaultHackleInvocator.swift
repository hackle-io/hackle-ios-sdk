import Foundation

class DefaultHackleInvocator: NSObject, HackleInvocator {
    private let processor: InvocationProcessor

    init(processor: InvocationProcessor) {
        self.processor = processor
    }

    func isInvocableString(string: String) -> Bool {
        return InvocationRequest.isInvocable(string: string)
    }

    func invoke(string: String, completionHandler: (String?) -> Void) {
        let result = invoke(string: string)
        completionHandler(result)
    }

    func invokeAsync(string: String, completionHandler: @escaping (String?) -> Void) {
        let response = response(string: string, isAsync: true)
        let json = response.toJsonString()
        guard let task = response.task else {
            completionHandler(json)
            return
        }
        let completion = UncheckedSendableBox(completionHandler)
        task.onComplete(queue: .main) {
            completion.value(json)
        }
    }

    func invoke(string: String) -> String {
        return response(string: string, isAsync: false).toJsonString()
    }

    private func response(string: String, isAsync: Bool) -> InvocationResponse<Any> {
        do {
            let request = try InvocationRequest.parse(string: string)
            FunctionCallMetrics.record(
                "HackleInvocator",
                request.command.rawValue,
                async: isAsync,
                deprecated: request.command == .setUserProperty
            )
            return processor.process(request: request)
        } catch {
            Log.error("Failed to parse Invocation: \(String(describing: error))")
            return InvocationResponse<Any>.error(error: error)
        }
    }
}
