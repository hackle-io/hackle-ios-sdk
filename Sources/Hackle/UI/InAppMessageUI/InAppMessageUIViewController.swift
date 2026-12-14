//
//  InAppMessageUIViewController.swift
//  Hackle
//
//  Created by yong on 2023/06/05.
//

import Foundation
import UIKit

extension HackleInAppMessageUI {
    class ViewController: UIViewController, HackleViewController {
        var context: InAppMessagePresentationContext
        var messageView: InAppMessageView
        var containerView: ContainerView
        weak var ui: HackleInAppMessageUI?

        private var presented: Bool = false

        init(
            ui: HackleInAppMessageUI,
            context: InAppMessagePresentationContext,
            messageView: InAppMessageView
        ) {
            self.ui = ui
            self.context = context
            self.messageView = messageView
            self.containerView = .init()

            super.init(nibName: nil, bundle: nil)
        }

        @available(*, unavailable)
        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented")
        }

        // LifeCycle
        override func loadView() {
            view = containerView
        }

        override func viewDidAppear(_ animated: Bool) {
            super.viewDidAppear(animated)
            if presented {
                return
            }

            view.addSubview(messageView)
            messageView.present()
            presented = true
        }

        // Orientation
        override func viewWillTransition(to size: CGSize, with coordinator: UIViewControllerTransitionCoordinator) {
            super.viewWillTransition(to: size, with: coordinator)
            if InAppMessage.Orientation(size: size) == InAppMessage.Orientation(size: view.bounds.size) {
                return
            }
            coordinator.animate { _ in
                self.messageView.closeInternal()
            }
        }
    }
}
