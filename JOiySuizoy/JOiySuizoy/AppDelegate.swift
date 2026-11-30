import UIKit

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    private(set) var startupCoordinator: LagoonEntryReefScene?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        let coordinator = LagoonEntryReefScene(reefCanvas: window)
        self.window = window
        startupCoordinator = coordinator
        coordinator.startOrResumeWave()
        window.makeKeyAndVisible()
        SuliJoyLagoonHarborService.shared.beginPearlHarborRenewalWatch()
        return true
    }

    func applicationDidBecomeActive(_ application: UIApplication) {
        startupCoordinator?.activeReefClipCell()
    }

    func applicationDidEnterBackground(_ application: UIApplication) {
        startupCoordinator?.backgroundView()
    }

    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        let token = deviceToken.map { String(format: "%02x", $0) }.joined()
        UserDefaults.standard.set(token, forKey: LagoonEntryKey.shoreReuseKey)
    }
}
