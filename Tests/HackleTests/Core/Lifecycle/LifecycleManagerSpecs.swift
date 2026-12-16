import Foundation
import Quick
import Nimble
import UIKit
@testable import Hackle

class LifecycleManagerSpecs: QuickSpec {
    override class func spec() {

        var viewManager: MockViewManager!
        var listener: MockLifecycleListener!
        var sut: ViewLifecycleManager!

        beforeEach {
            viewManager = MockViewManager()
            listener = MockLifecycleListener()
            sut = ViewLifecycleManager(viewManager: viewManager, clock: FixedClock(date: Date(timeIntervalSince1970: 42)))
            sut.addListener(listener: listener)
        }

        describe("viewWillAppear") {
            context("when top is nil") {
                it("should not call listener") {
                    let vc = UIViewController()
                    viewManager.top = nil
                    viewManager.isOwnedView = true

                    MainActor.assumeIsolated { sut.viewWillAppear(vc: vc) }

                    verify(exactly: 0) {
                        listener.onLifecycleMock
                    }
                }
            }

            context("when isOwnedView is false") {
                it("should not call listener") {
                    let vc = UIViewController()
                    let top = UIViewController()
                    viewManager.top = top
                    viewManager.isOwnedView = false

                    MainActor.assumeIsolated { sut.viewWillAppear(vc: vc) }

                    verify(exactly: 0) {
                        listener.onLifecycleMock
                    }
                }
            }

            context("when top is valid and isOwnedView is true") {
                it("should call listener with correct parameters") {
                    let vc = TestViewController()
                    let top = TopViewController()
                    viewManager.top = top
                    viewManager.isOwnedView = true

                    MainActor.assumeIsolated { sut.viewWillAppear(vc: vc) }

                    verify(exactly: 1) {
                        listener.onLifecycleMock
                    }
                    let (lifecycle, timestamp) = listener.onLifecycleMock.firstInvokation().arguments
                    if case let .viewWillAppear(v, t) = lifecycle {
                        expect(v).to(equal(Screen.builder(name: "TestViewController", className: "TestViewController").build()))
                        expect(t).to(equal(Screen.builder(name: "TopViewController", className: "TopViewController").build()))
                    } else {
                        fail("viewWillAppear")
                    }
                    expect(timestamp).to(equal(Date(timeIntervalSince1970: 42)))
                }
            }
        }

        describe("viewDidAppear") {
            context("when top is nil") {
                it("should not call listener") {
                    let vc = UIViewController()
                    viewManager.top = nil
                    viewManager.isOwnedView = true

                    MainActor.assumeIsolated { sut.viewDidAppear(vc: vc) }

                    verify(exactly: 0) {
                        listener.onLifecycleMock
                    }
                }
            }

            context("when isOwnedView is false") {
                it("should not call listener") {
                    let vc = UIViewController()
                    let top = UIViewController()
                    viewManager.top = top
                    viewManager.isOwnedView = false

                    MainActor.assumeIsolated { sut.viewDidAppear(vc: vc) }

                    verify(exactly: 0) {
                        listener.onLifecycleMock
                    }
                }
            }

            context("when top is valid and isOwnedView is true") {
                it("should call listener with correct parameters") {
                    let vc = TestViewController()
                    let top = TopViewController()
                    viewManager.top = top
                    viewManager.isOwnedView = true

                    MainActor.assumeIsolated { sut.viewDidAppear(vc: vc) }

                    verify(exactly: 1) {
                        listener.onLifecycleMock
                    }
                    let (lifecycle, timestamp) = listener.onLifecycleMock.firstInvokation().arguments
                    if case let .viewDidAppear(v, t) = lifecycle {
                        expect(v).to(equal(Screen.builder(name: "TestViewController", className: "TestViewController").build()))
                        expect(t).to(equal(Screen.builder(name: "TopViewController", className: "TopViewController").build()))
                    } else {
                        fail("viewDidAppear")
                    }
                    expect(timestamp).to(equal(Date(timeIntervalSince1970: 42)))
                }
            }
        }

        describe("viewWillDisappear") {
            context("when top is nil") {
                it("should not call listener") {
                    let vc = UIViewController()
                    viewManager.top = nil
                    viewManager.isOwnedView = true

                    MainActor.assumeIsolated { sut.viewWillDisappear(vc: vc) }

                    verify(exactly: 0) {
                        listener.onLifecycleMock
                    }
                }
            }

            context("when isOwnedView is false") {
                it("should not call listener") {
                    let vc = UIViewController()
                    let top = UIViewController()
                    viewManager.top = top
                    viewManager.isOwnedView = false

                    MainActor.assumeIsolated { sut.viewWillDisappear(vc: vc) }

                    verify(exactly: 0) {
                        listener.onLifecycleMock
                    }
                }
            }

            context("when top is valid and isOwnedView is true") {
                it("should call listener with correct parameters") {
                    let vc = TestViewController()
                    let top = TopViewController()
                    viewManager.top = top
                    viewManager.isOwnedView = true

                    MainActor.assumeIsolated { sut.viewWillDisappear(vc: vc) }

                    verify(exactly: 1) {
                        listener.onLifecycleMock
                    }
                    let (lifecycle, timestamp) = listener.onLifecycleMock.firstInvokation().arguments
                    if case let .viewWillDisappear(v, t) = lifecycle {
                        expect(v).to(equal(Screen.builder(name: "TestViewController", className: "TestViewController").build()))
                        expect(t).to(equal(Screen.builder(name: "TopViewController", className: "TopViewController").build()))
                    } else {
                        fail("viewWillDisappear")
                    }
                    expect(timestamp).to(equal(Date(timeIntervalSince1970: 42)))
                }
            }
        }

        describe("viewDidDisappear") {
            context("when top is nil") {
                it("should not call listener") {
                    let vc = UIViewController()
                    viewManager.top = nil
                    viewManager.isOwnedView = true

                    MainActor.assumeIsolated { sut.viewDidDisappear(vc: vc) }

                    verify(exactly: 0) {
                        listener.onLifecycleMock
                    }
                }
            }

            context("when isOwnedView is false") {
                it("should not call listener") {
                    let vc = UIViewController()
                    let top = UIViewController()
                    viewManager.top = top
                    viewManager.isOwnedView = false

                    MainActor.assumeIsolated { sut.viewDidDisappear(vc: vc) }

                    verify(exactly: 0) {
                        listener.onLifecycleMock
                    }
                }
            }

            context("when top is valid and isOwnedView is true") {
                it("should call listener with correct parameters") {
                    let vc = TestViewController()
                    let top = TopViewController()
                    viewManager.top = top
                    viewManager.isOwnedView = true

                    MainActor.assumeIsolated { sut.viewDidDisappear(vc: vc) }

                    verify(exactly: 1) {
                        listener.onLifecycleMock
                    }
                    let (lifecycle, timestamp) = listener.onLifecycleMock.firstInvokation().arguments
                    if case let .viewDidDisappear(v, t) = lifecycle {
                        expect(v).to(equal(Screen.builder(name: "TestViewController", className: "TestViewController").build()))
                        expect(t).to(equal(Screen.builder(name: "TopViewController", className: "TopViewController").build()))
                    } else {
                        fail("viewDidDisappear")
                    }
                    expect(timestamp).to(equal(Date(timeIntervalSince1970: 42)))
                }
            }
        }

        describe("dispatch queue") {
            it("should not retain view controllers while lifecycle is pending in queue") {
                let queue = DispatchQueue(label: "LifecycleManagerSpecs")
                sut.setDispatchQueue(queue: queue)
                viewManager.isOwnedView = true
                weak var weakVc: UIViewController?
                weak var weakTop: UIViewController?

                queue.suspend()
                autoreleasepool {
                    let vc = UIViewController()
                    let top = UIViewController()
                    weakVc = vc
                    weakTop = top
                    viewManager.top = top
                    MainActor.assumeIsolated { sut.viewDidDisappear(vc: vc) }
                    viewManager.top = nil
                }
                let retainedVc = weakVc != nil
                let retainedTop = weakTop != nil
                queue.resume()
                queue.await()

                expect(retainedVc).to(beFalse())
                expect(retainedTop).to(beFalse())
                verify(exactly: 1) {
                    listener.onLifecycleMock
                }
            }
        }
    }

    private class TestViewController: UIViewController {

    }

    private class TopViewController: UIViewController {

    }
}
