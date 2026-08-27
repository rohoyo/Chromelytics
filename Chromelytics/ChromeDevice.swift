//
//  ChromeDevice.swift
//  Chromelytics
//
//  Created by Rudy Hoyo on 8/26/26.
//

import Foundation

/// Represents the domain model for a single ChromeOS device in Google Workspace Admin.
struct ChromeDevice: Identifiable, Codable {
    let id: String            // Google's internal unique device identifier
    let serialNumber: String  // Hardware serial number
    let assetTag: String      // Organization asset tag ID
    let status: String        // Enrollment status (e.g., ACTIVE, DISABLED)
    let model: String         // Hardware model string
    let osVersion: String     // ChromeOS build string
    let orgUnitPath: String   // Google Workspace Organizational Unit (OU) path
    let lastSync: String      // Last check-in timestamp (ISO 8601 string)
    let ipAddress: String?    // Active IP address
    let recentUser: String?   // Email of the last signed-in user
    
    /// Default mock data instance for Canvas Previews and initial UI state.
    static let mock = ChromeDevice(
        id: "ce3371f6-b0f2-4c2f-9303-b08a69a64c9d",
        serialNumber: "5CD052990D",
        assetTag: "40238",
        status: "ACTIVE",
        model: "HP Chromebook 11A G8 EE",
        osVersion: "143.0.7499.203",
        orgUnitPath: "/Chromebooks/0_KCCP/Chromebooks/MS/KAI",
        lastSync: "2026-03-25T20:02:38.007Z",
        ipAddress: "192.168.1.45",
        recentUser: "student@kippsocal.org"
    )
}
