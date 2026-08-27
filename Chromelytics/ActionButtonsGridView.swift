//
//  ActionButtonsGridView.swift
//  Chromelytics
//
//  Created by Rudy Hoyo on 8/26/26.
//

import SwiftUI

struct ActionButtonsGridView: View {
    let device: ChromeDevice
    
    var body: some View {
        LazyVGrid(
            columns: [
                GridItem(.flexible(), spacing: 5),
                GridItem(.flexible(), spacing: 5)
            ],
            spacing: 5
        ) {
            ActionButtonView(
                title: "Log Repair",
                icon: "wrench.and.screwdriver.fill",
                color: .orange
            ) {
                handleLogRepair()
            }
            
            ActionButtonView(
                title: "Deprovision",
                icon: "trash.fill",
                color: .red
            ) {
                handleDeprovision()
            }
            
            ActionButtonView(
                title: "Reboot Device",
                icon: "arrow.clockwise",
                color: .blue
            ) {
                handleReboot()
            }
            
            ActionButtonView(
                title: "Disable",
                icon: "slash.circle.fill",
                color: .purple
            ) {
                handleDisable()
            }
            
            ActionButtonView(
                title: "Change OU",
                icon: "folder.fill",
                color: .indigo
            ) {
                handleChangeOU()
            }
            
            ActionButtonView(
                title: "View History",
                icon: "clock.fill",
                color: .teal
            ) {
                handleViewHistory()
            }
        }
    }
    
    // MARK: - Action Handler Workflows
    
    private func handleLogRepair() {
        print("Logging repair workflow for Serial: \(device.serialNumber)")
    }
    
    private func handleDeprovision() {
        print("Deprovisioning workflow triggered for Device ID: \(device.id)")
    }
    
    private func handleReboot() {
        print("Rebooting device: \(device.serialNumber)")
    }
    
    private func handleDisable() {
        print("Disabling device status for: \(device.assetTag)")
    }
    
    private func handleChangeOU() {
        print("Changing OU for device current path: \(device.orgUnitPath)")
    }
    
    private func handleViewHistory() {
        print("Fetching history log for: \(device.serialNumber)")
    }
}

#Preview {
    ActionButtonsGridView(device: .mock)
        .padding()
}
