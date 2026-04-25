import SwiftUI
import UIKit

// MARK: - Hide tab bar on pushed views

/// Apply `.hideTabBar(true)` on views pushed via NavigationStack.
/// Apply `.hideTabBar(false)` on root list views to restore on back.
extension View {
    func hideTabBar(_ hide: Bool = true) -> some View {
        background(TabBarController(hide: hide))
    }
}

private struct TabBarController: UIViewControllerRepresentable {
    let hide: Bool

    func makeUIViewController(context: Context) -> TabBarHostController {
        let vc = TabBarHostController()
        vc.shouldHide = hide
        return vc
    }

    func updateUIViewController(_ vc: TabBarHostController, context: Context) {
        vc.shouldHide = hide
    }
}

private class TabBarHostController: UIViewController {
    var shouldHide = false

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        setTabBar(hidden: shouldHide)
    }

    private func setTabBar(hidden: Bool) {
        tabBarController?.tabBar.isHidden = hidden
    }
}
