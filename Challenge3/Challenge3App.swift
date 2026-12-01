import SwiftUI
#if canImport(UIKit)
import UIKit
final class AppDelegate: NSObject, UIApplicationDelegate {
    static let defaultOrientationLock: UIInterfaceOrientationMask = UIDevice.current.userInterfaceIdiom == .pad ? .all : .portrait
    static var orientationLock: UIInterfaceOrientationMask = defaultOrientationLock
    func application(_ application: UIApplication, supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
        Self.orientationLock
    }
}
#endif
@main
struct Challenge3App: App {
    #if canImport(UIKit)
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    #endif
    var body: some Scene {
        WindowGroup {
            HomeView()
        }
    }
}
