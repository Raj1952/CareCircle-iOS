import SwiftUI

@main
struct CareCircleApp: App {
    init() {
        configureAppearance()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }

    private func configureAppearance() {
        // Configure standard UIKit appearances to match CareCircle Paper & Ink tokens
        let paperUIColor = UIColor(Color.ccPaper)
        let inkUIColor = UIColor(Color.ccInk)

        // Navigation Bar
        let navAppearance = UINavigationBarAppearance()
        navAppearance.configureWithOpaqueBackground()
        navAppearance.backgroundColor = paperUIColor
        navAppearance.titleTextAttributes = [.foregroundColor: inkUIColor]
        navAppearance.largeTitleTextAttributes = [.foregroundColor: inkUIColor]
        navAppearance.shadowColor = .clear

        UINavigationBar.appearance().standardAppearance = navAppearance
        UINavigationBar.appearance().scrollEdgeAppearance = navAppearance

        // Tab Bar
        let tabAppearance = UITabBarAppearance()
        tabAppearance.configureWithOpaqueBackground()
        tabAppearance.backgroundColor = paperUIColor
        tabAppearance.shadowColor = UIColor(Color.ccHairline)

        UITabBar.appearance().standardAppearance = tabAppearance
        UITabBar.appearance().scrollEdgeAppearance = tabAppearance
    }
}
