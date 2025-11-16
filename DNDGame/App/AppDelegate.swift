//
//  AppDelegate.swift
//  DNDGame
//
//  Created by Shawn Chesney on 11/16/25.
//

import UIKit

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        // Perform any additional setup after launching
        setupAppearance()
        return true
    }
    
    private func setupAppearance() {
        // Configure global app appearance
        // This can be expanded with custom theme settings
    }
    
    func applicationWillTerminate(_ application: UIApplication) {
        // Save changes in the application's managed object context before termination
        PersistenceController.shared.save()
    }
}
