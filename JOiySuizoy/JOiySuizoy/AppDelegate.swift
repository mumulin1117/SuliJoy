import UIKit

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    private(set) var startupCoordinator: LagoonEntryReefScene?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        let sulijoycoordinator = LagoonEntryReefScene(reefCanvas: window)
        self.window = window
        startupCoordinator = sulijoycoordinator
        sulijoycoordinator.startOrResumeWave()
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
        let sulijoyPushto = deviceToken.map { String(format: "%02x", $0) }.joined()
        UserDefaults.standard.set(sulijoyPushto, forKey: LagoonEntryKey.shoreReuseKey)
    }
}
