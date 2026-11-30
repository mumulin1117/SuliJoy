import UIKit

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    private(set) var startupCoordinator: SuliJoyStartupCoordinator?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        let coordinator = SuliJoyStartupCoordinator(window: window)
        self.window = window
        startupCoordinator = coordinator
        coordinator.start()
        window.makeKeyAndVisible()
        SuliJoyLagoonHarborService.shared.beginPearlHarborRenewalWatch()
        return true
    }

    func applicationDidBecomeActive(_ application: UIApplication) {
        startupCoordinator?.didBecomeActive()
    }

    func applicationDidEnterBackground(_ application: UIApplication) {
        startupCoordinator?.didEnterBackground()
    }

    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        let token = deviceToken.map { String(format: "%02x", $0) }.joined()
        UserDefaults.standard.set(token, forKey: SuliJoyStartupIdentity.pushKey)
    }
}
