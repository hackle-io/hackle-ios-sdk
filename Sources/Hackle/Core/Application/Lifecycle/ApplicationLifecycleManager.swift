//
//  ApplicationLifecycleManager.swift
//  Hackle
//
//  Created by sungwoo.yeo on 10/2/25.
//

import Foundation
import UIKit

protocol ApplicationLifecycleManager {
    var currentState: ApplicationState { get }

    func addListener(listener: ApplicationLifecycleListener)
}

class DefaultApplicationLifecycleManager: ApplicationLifecycleManager, ApplicationLifecyclePublisher, @unchecked Sendable {
    static let shared = DefaultApplicationLifecycleManager(
        viewManager: DefaultViewManager.shared,
        clock: SystemClock.shared
    )

    private let viewManager: ViewManager
    private let clock: Clock
    private var queue: DispatchQueue?
    private var listeners: [ApplicationLifecycleListener] = []
    
    private var _currentState: ApplicationState? = nil
    var currentState: ApplicationState {
        get {
            _currentState ?? .background
        }
    }
    private let firstLaunch: AtomicReference<Bool> = AtomicReference(value: true)
    
    private init(viewManager: ViewManager, clock: Clock) {
        self.viewManager = viewManager
        self.clock = clock
    }
    
    func setDispatchQueue(queue: DispatchQueue) {
        self.queue = queue
    }
    
    func addListener(listener: ApplicationLifecycleListener) {
        listeners.append(listener)
    }
    
    @MainActor func didBecomeActive() {
        guard firstLaunch.get() else {
            return
        }

        self.willEnterForeground()
    }

    @MainActor func publishWillEnterForegroundIfNeeded() {
        guard let _ = viewManager.topViewController(),
              self.firstLaunch.get() else {
            return
        }

        self.willEnterForeground()
    }

    @MainActor func willEnterForeground() {
        firstLaunch.set(newValue: false)
        let topScreen = viewManager.topViewController().map(Screen.from)
        execute {
            Log.debug("ApplicationLifecycleManager.willEnterForeground")
            for listener in self.listeners {
                listener.onForeground(topScreen, timestamp: self.clock.now(), isFromBackground: self._currentState == .background)
            }
            self._currentState = .foreground
        }
    }

    @MainActor func didEnterBackground() {
        let topScreen = viewManager.topViewController().map(Screen.from)
        execute {
            Log.debug("ApplicationLifecycleManager.didEnterBackground")
            for listener in self.listeners {
                listener.onBackground(topScreen, timestamp: self.clock.now())
            }
            self._currentState = .background
        }
    }
    
    private func execute(_ action: @escaping @Sendable () -> Void) {
        if let queue = queue {
            queue.async(execute: action)
        } else {
            action()
        }
    }
}
