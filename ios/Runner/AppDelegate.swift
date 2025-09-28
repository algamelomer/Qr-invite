import AdjustSdk
import UIKit
import Flutter

@main
@objc class AppDelegate: FlutterAppDelegate {
    
    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        
        GeneratedPluginRegistrant.register(with: self)
        
        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }
    
    // Handle Universal Links (invoked when a universal link is clicked and app is launched)
    override func application(
        _ application: UIApplication,
        continue userActivity: NSUserActivity,
        restorationHandler: @escaping ([UIUserActivityRestoring]?) -> Void
    ) -> Bool {
        
        
        if userActivity.activityType == NSUserActivityTypeBrowsingWeb {
            if let incomingURL = userActivity.webpageURL {
                // call the below method to resolve deep link
                ADJLinkResolution.resolveLink(
                    with: incomingURL,
                    resolveUrlSuffixArray: ["invite-app.go.link"],
                    callback: { resolvedURL in
                        self.navigateToHome()
                        if let resolvedDeeplink = resolvedURL {
                            // call the below method to send deep link to Adjust's servers
                            if let deeplink = ADJDeeplink(deeplink: resolvedDeeplink) {
                                Adjust.processDeeplink(deeplink)
                            }
                        }
                    })
            }
        } else {
            return false
        }
        return true
    }
    
    // Handle Custom URL Scheme links (e.g., invite-qr://...)
    override func application(
        _ app: UIApplication,
        open url: URL,
        options: [UIApplication.OpenURLOptionsKey: Any] = [:]
    ) -> Bool {
        self.navigateToHome()
        // Send the deep link URL to Adjust for tracking
        if let deeplink = ADJDeeplink(deeplink: url) {
            Adjust.processDeeplink(deeplink)
        }
        
        return true
    }
    
    private func navigateToHome() {
        DispatchQueue.main.async {
            if let flutterViewController = UIApplication.shared.delegate?.window??.rootViewController as? FlutterViewController {
                let channel = FlutterMethodChannel(name: "deep_link_channel", binaryMessenger: flutterViewController.binaryMessenger)
                channel.invokeMethod("navigateToHome", arguments: nil)
            }
        }
    }
}

