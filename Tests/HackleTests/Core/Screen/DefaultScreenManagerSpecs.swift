import Foundation
import Quick
import Nimble
import UIKit
@testable import Hackle

class DefaultScreenManagerSpecs: QuickSpec {
    override class func spec() {
        var userManager: MockUserManager!
        var listener: MockScreenListener!
        var sut: DefaultScreenManager!

        beforeEach {
            userManager = MockUserManager()
            listener = MockScreenListener()
            sut = DefaultScreenManager(userManager: userManager, manualScreenViewDedupEnabled: true)
            sut.addListener(listener: listener)
        }
        
        describe("setCurrentScreen") {
            it("when call setCurrentScreen, updateScreen is call") {
                let screen = Screen.builder(name: "name", className: "class").build()
                sut.setCurrentScreen(screen: screen, timestamp: Date(timeIntervalSince1970: 42))
                
                expect(sut.currentScreen).to(equal(screen))
                verify(exactly: 0) {
                    listener.onScreenEndedMock
                }
                verify(exactly: 1) {
                    listener.onScreenStartedMock
                }
            }
        }

        describe("updateScreen") {
            it("when first screen then start screen") {
                // given
                let screen = Screen.builder(name: "name", className: "class").build()

                // when
                sut.updateScreen(screen: screen, timestamp: Date(timeIntervalSince1970: 42))

                // then
                expect(sut.currentScreen).to(equal(screen))
                verify(exactly: 0) {
                    listener.onScreenEndedMock
                }
                verify(exactly: 1) {
                    listener.onScreenStartedMock
                }
            }

            it("when current screen and new screen are same then do nothing") {
                // given
                let screen = Screen.builder(name: "name", className: "class").build()
                sut.updateScreen(screen: screen, timestamp: Date(timeIntervalSince1970: 42))

                // when
                sut.updateScreen(screen: screen, timestamp: Date(timeIntervalSince1970: 43))

                // then
                expect(sut.currentScreen).to(equal(screen))
                verify(exactly: 0) {
                    listener.onScreenEndedMock
                }
                verify(exactly: 1) {
                    listener.onScreenStartedMock
                }
                let (previousScreen, currentScreen, _, timestamp) = listener.onScreenStartedMock.firstInvokation().arguments
                expect(previousScreen).to(beNil())
                expect(currentScreen).to(equal(screen))
                expect(timestamp).to(equal(Date(timeIntervalSince1970: 42)))
            }

            it("when current screen and new screen are different then start new screen") {
                let listener2 = ScreenListenerStub(screenManager: sut)
                sut.addListener(listener: listener2)

                let screen = Screen.builder(name: "name", className: "class").build()
                sut.updateScreen(screen: screen, timestamp: Date(timeIntervalSince1970: 42))
                expect(listener2.onScreenEndedScreens).to(beEmpty())
                expect(listener2.onScreenStartedScreens[0].0).to(equal(screen))
                expect(listener2.onScreenStartedScreens[0].1).to(equal(screen))

                let newScreen = Screen.builder(name: "new_name", className: "new_class").build()
                sut.updateScreen(screen: newScreen, timestamp: Date(timeIntervalSince1970: 43))

                expect(listener2.onScreenEndedScreens[0].0).to(equal(screen))
                expect(listener2.onScreenEndedScreens[0].1).to(equal(screen))
                expect(listener2.onScreenStartedScreens[1].0).to(equal(newScreen))
                expect(listener2.onScreenStartedScreens[1].1).to(equal(newScreen))

                expect(sut.currentScreen).to(equal(newScreen))
                verify(exactly: 1) {
                    listener.onScreenEndedMock
                }
                let (endScreen, _, endTs) = listener.onScreenEndedMock.firstInvokation().arguments
                expect(endScreen).to(equal(screen))
                expect(endTs).to(equal(Date(timeIntervalSince1970: 43)))
                verify(exactly: 2) {
                    listener.onScreenStartedMock
                }
                let (previousScreen, currentScreen, _, timestamp) = listener.onScreenStartedMock.invokations()[0].arguments
                expect(previousScreen).to(beNil())
                expect(currentScreen).to(equal(screen))
                expect(timestamp).to(equal(Date(timeIntervalSince1970: 42)))

                let (previousScreen2, currentScreen2, _, timestamp2) = listener.onScreenStartedMock.invokations()[1].arguments
                expect(previousScreen2).to(equal(screen))
                expect(currentScreen2).to(equal(newScreen))
                expect(timestamp2).to(equal(Date(timeIntervalSince1970: 43)))
            }
        }

        describe("onLifecycle") {
            context("viewDidAppear") {
                it("update screen with top view") {
                    sut.onLifecycle(lifecycle: .viewDidAppear(screen: Screen.from(TestViewController()), topScreen: Screen.from(TopViewController())), timestamp: Date())
                    expect(sut.currentScreen).to(equal(Screen.builder(name: "TopViewController", className: "TopViewController").build()))
                }
            }

            context("viewDidDisappear") {
                it("update screen with top view") {
                    sut.onLifecycle(lifecycle: .viewDidDisappear(screen: Screen.from(TestViewController()), topScreen: Screen.from(TopViewController())), timestamp: Date())
                    expect(sut.currentScreen).to(equal(Screen.builder(name: "TopViewController", className: "TopViewController").build()))
                }
            }

            it("do nothing for viewWillAppear and viewWillDisappear") {
                sut.onLifecycle(lifecycle: .viewWillAppear(screen: Screen.from(TestViewController()), topScreen: Screen.from(TopViewController())), timestamp: Date())
                sut.onLifecycle(lifecycle: .viewWillDisappear(screen: Screen.from(TestViewController()), topScreen: Screen.from(TopViewController())), timestamp: Date())
                expect(sut.currentScreen).to(beNil())
            }
        }

        describe("manualScreenViewDedupEnabled") {
            it("when manualScreenViewDedupEnabled is false, current screen and new screen are same then publish again") {
                // given
                let dedupUserManager = MockUserManager()
                let dedupListener = MockScreenListener()
                let dedupSut = DefaultScreenManager(userManager: dedupUserManager, manualScreenViewDedupEnabled: false)
                dedupSut.addListener(listener: dedupListener)

                let screen = Screen.builder(name: "name", className: "class").build()
                dedupSut.setCurrentScreen(screen: screen, timestamp: Date(timeIntervalSince1970: 42))

                // when
                dedupSut.setCurrentScreen(screen: screen, timestamp: Date(timeIntervalSince1970: 43))

                // then
                verify(exactly: 2) {
                    dedupListener.onScreenStartedMock
                }
                verify(exactly: 1) {
                    dedupListener.onScreenEndedMock
                }

                let (previousScreen, currentScreen, _, _) = dedupListener.onScreenStartedMock.invokations()[1].arguments
                expect(previousScreen).to(equal(screen))
                expect(currentScreen).to(equal(screen))

                let (endScreen, _, _) = dedupListener.onScreenEndedMock.firstInvokation().arguments
                expect(endScreen).to(equal(screen))
            }

            it("when manualScreenViewDedupEnabled is false, same top view appears again then do nothing") {
                let dedupUserManager = MockUserManager()
                let dedupListener = MockScreenListener()
                let dedupSut = DefaultScreenManager(userManager: dedupUserManager, manualScreenViewDedupEnabled: false)
                dedupSut.addListener(listener: dedupListener)

                dedupSut.onLifecycle(lifecycle: .viewDidAppear(screen: Screen.from(TestViewController()), topScreen: Screen.from(TopViewController())), timestamp: Date())
                dedupSut.onLifecycle(lifecycle: .viewDidAppear(screen: Screen.from(TestViewController()), topScreen: Screen.from(TopViewController())), timestamp: Date())

                verify(exactly: 1) {
                    dedupListener.onScreenStartedMock
                }
                verify(exactly: 0) {
                    dedupListener.onScreenEndedMock
                }
            }

            it("when manualScreenViewDedupEnabled is false, foreground with same top view then do nothing") {
                let dedupUserManager = MockUserManager()
                let dedupListener = MockScreenListener()
                let dedupSut = DefaultScreenManager(userManager: dedupUserManager, manualScreenViewDedupEnabled: false)
                dedupSut.addListener(listener: dedupListener)

                dedupSut.onLifecycle(lifecycle: .viewDidAppear(screen: Screen.from(TestViewController()), topScreen: Screen.from(TopViewController())), timestamp: Date())
                dedupSut.onForeground(Screen.from(TopViewController()), timestamp: Date(), isFromBackground: true)

                verify(exactly: 1) {
                    dedupListener.onScreenStartedMock
                }
                verify(exactly: 0) {
                    dedupListener.onScreenEndedMock
                }
            }

            it("when manualScreenViewDedupEnabled is false, current screen and new screen are different then start new screen") {
                // given
                let dedupUserManager = MockUserManager()
                let dedupListener = MockScreenListener()
                let dedupSut = DefaultScreenManager(userManager: dedupUserManager, manualScreenViewDedupEnabled: false)
                dedupSut.addListener(listener: dedupListener)

                let screen = Screen.builder(name: "name", className: "class").build()
                let newScreen = Screen.builder(name: "new_name", className: "new_class").build()
                dedupSut.updateScreen(screen: screen, timestamp: Date(timeIntervalSince1970: 42))

                // when
                dedupSut.updateScreen(screen: newScreen, timestamp: Date(timeIntervalSince1970: 43))

                // then
                expect(dedupSut.currentScreen).to(equal(newScreen))
                verify(exactly: 2) {
                    dedupListener.onScreenStartedMock
                }
                verify(exactly: 1) {
                    dedupListener.onScreenEndedMock
                }
            }
        }
    }

    private class TestViewController: UIViewController {

    }

    private class TopViewController: UIViewController {

    }

    private class ScreenListenerStub: ScreenListener {

        private let screenManager: ScreenManager

        init(screenManager: ScreenManager) {
            self.screenManager = screenManager
        }

        var onScreenStartedScreens = [(Screen?, Screen)]()
        var onScreenEndedScreens = [(Screen?, Screen)]()

        func onScreenStarted(previousScreen: Screen?, currentScreen: Screen, user: User, timestamp: Date) {
            onScreenStartedScreens.append((screenManager.currentScreen, currentScreen))
        }

        func onScreenEnded(screen: Screen, user: User, timestamp: Date) {
            onScreenEndedScreens.append((screenManager.currentScreen, screen))
        }
    }
}


