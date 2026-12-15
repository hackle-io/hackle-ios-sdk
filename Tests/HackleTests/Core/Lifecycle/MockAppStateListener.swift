import Foundation
import UIKit
import MockingKit
@testable import Hackle

class MockApplicationLifecycleListener: Mock, ApplicationLifecycleListener {

    lazy var onForegroundMock = MockFunction(self, onForeground)
    lazy var onBackgroundMock = MockFunction(self, onBackground)

    func onForeground(_ topScreen: Screen?, timestamp: Date, isFromBackground: Bool) {
        call(onForegroundMock, args: (topScreen, timestamp, isFromBackground))
    }

    func onBackground(_ topScreen: Screen?, timestamp: Date) {
        call(onBackgroundMock, args: (topScreen, timestamp))
    }
}
