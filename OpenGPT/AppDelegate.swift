import UIKit

@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        window = UIWindow(frame: UIScreen.main.bounds)
        let chat = ChatViewController()
        let navigation = UINavigationController(rootViewController: chat)
        window?.rootViewController = navigation
        window?.backgroundColor = UIColor(hex: 0x101216)
        window?.makeKeyAndVisible()
        return true
    }
}
