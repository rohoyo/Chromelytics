//
//  ChromelyticsApp.swift
//  Chromelytics
//
//  Created by Rudy Hoyo on 8/17/26.
//

import SwiftUI

@main
struct ChromelyticsApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .windowResizability(.contentSize) // Instructs macOS to shrink-wrap the window to the exact layout size
    }
}
