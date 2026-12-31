import Foundation
import Nimble
import Quick

@testable import Hackle

class DefaultInAppMessageTriggerHandlerSpecs: QuickSpec {
    override class func spec() {

        var scheduleProcessor: SemaphoreScheduleProcessor!
        var sut: DefaultInAppMessageTriggerHandler!

        beforeEach {
            scheduleProcessor = SemaphoreScheduleProcessor()
            sut = DefaultInAppMessageTriggerHandler(
                scheduleProcessor: scheduleProcessor
            )
        }

        it("handle") {
            // given
            let inAppMessage = InAppMessageEntity.create()
            let event = UserEvents.track("test", timestamp: 42)
            let trigger = InAppMessageTrigger(inAppMessage: inAppMessage, reason: DecisionReason.IN_APP_MESSAGE_TARGET, event: event)

            // when
            try sut.handle(trigger: trigger)

            // then
            expect(scheduleProcessor.processed.wait(timeout: .now() + 5)) == .success
            let request = scheduleProcessor.request.get()
            expect(request?.scheduleType) == .triggered
            expect(request?.requestedAt) == Date(timeIntervalSince1970: 42)
        }
    }
}

private final class SemaphoreScheduleProcessor: InAppMessageScheduleProcessor {
    let request = AtomicReference<InAppMessageScheduleRequest?>(value: nil)
    let processed = DispatchSemaphore(value: 0)

    func process(request: InAppMessageScheduleRequest) async -> InAppMessageScheduleResponse {
        self.request.set(newValue: request)
        processed.signal()
        return InAppMessageScheduleResponse.of(request: request, code: .deliver)
    }
}
