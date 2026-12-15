import Foundation
import UIKit

enum ViewLifecycle {
    case viewWillAppear(screen: Screen, topScreen: Screen)
    case viewDidAppear(screen: Screen, topScreen: Screen)
    case viewWillDisappear(screen: Screen, topScreen: Screen)
    case viewDidDisappear(screen: Screen, topScreen: Screen)
}

extension ViewLifecycle: CustomStringConvertible {
    public var description: String {
        switch self {
        case .viewWillAppear(let screen, let topScreen):
            return "viewWillAppear(vc: \(screen.className), top: \(topScreen.className)"
        case .viewDidAppear(let screen, let topScreen):
            return "viewDidAppear(vc: \(screen.className), top: \(topScreen.className)"
        case .viewWillDisappear(let screen, let topScreen):
            return "viewWillDisappear(vc: \(screen.className), top: \(topScreen.className)"
        case .viewDidDisappear(let screen, let topScreen):
            return "viewDidDisappear(vc: \(screen.className), top: \(topScreen.className)"
        }
    }
}
