import UIKit

@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        let appWindow = UIWindow(frame: UIScreen.main.bounds)

        let chat = ChatViewController()
        let navigation = UINavigationController(rootViewController: chat)

        appWindow.rootViewController = navigation
        ThemeManager.shared.apply(to: appWindow)

        window = appWindow
        appWindow.makeKeyAndVisible()

        return true
    }
}
