//
//  DeviceDetailView.swift
//  Chromelytics
//
//  Created by Rudy Hoyo on 8/17/26.
//

import SwiftUI

struct DeviceDetailView: View {
    let device: ChromeDevice

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            Image("google-chromebook")
                .resizable()
                .scaledToFit()
                .frame(width: 56, height: 56)
                .padding(4)
                .background(Color.accentColor.opacity(0.08))
                .cornerRadius(10)

            Grid(alignment: .leading, horizontalSpacing: 20, verticalSpacing: 8) {

                // Row 1: Serial Number | Model
                GridRow {
                    GridLabel("Serial Number:")
                    GridValue(device.serialNumber)
                    GridLabel("Model:")
                    GridValue(formattedModel(device.model))
                }

                // Row 2: Asset Tag | OU
                GridRow {
                    GridLabel("Asset Tag:")
                    GridValue(device.assetTag)
                    GridLabel("OU:")
                    GridValue(formattedOU(device.orgUnitPath))
                }

                // Row 3: OS Version | IP Address
                GridRow {
                    GridLabel("OS Version:")
                    GridValue(formattedOSVersion(device.osVersion))
                    GridLabel("IP Address:")
                    GridValue(device.ipAddress ?? "N/A")
                }

                // Row 4: Last Check-in | Status
                GridRow {
                    GridLabel("Last Check-in:")
                    GridValue(formattedLastSync(device.lastSync))
                    GridLabel("Status:")

                    HStack {
                        Text(device.status)
                            .font(.caption)
                            .bold()
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(statusColor(device.status).opacity(0.15))
                            .foregroundColor(statusColor(device.status))
                            .clipShape(Capsule())
                    }
                }
            }
            .font(.body)

            Spacer(minLength: 0)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.windowBackgroundColor))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.gray.opacity(0.15), lineWidth: 1)
        )
    }

    // MARK: - String Formatting Helpers

    /// Trims OS Version down to format XXX.X.XX (e.g. "143.0.7499.203" -> "143.0.74")
    private func formattedOSVersion(_ version: String) -> String {
        let parts = version.components(separatedBy: ".")
        guard parts.count >= 3 else { return version }
        let buildPrefix = String(parts[2].prefix(2))
        return "\(parts[0]).\(parts[1]).\(buildPrefix)"
    }

    /// Formats ISO 8601 strings into readable MM/DD/YYYY format
    private func formattedLastSync(_ syncString: String) -> String {
        let isoFormatter = ISO8601DateFormatter()
        isoFormatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        
        var date = isoFormatter.date(from: syncString)
        if date == nil {
            isoFormatter.formatOptions = [.withInternetDateTime]
            date = isoFormatter.date(from: syncString)
        }

        guard let validDate = date else { return syncString.isEmpty ? "N/A" : syncString }

        let displayFormatter = DateFormatter()
        displayFormatter.dateFormat = "MM/dd/yyyy"
        return displayFormatter.string(from: validDate)
    }

    /// Takes the first model before slashes and strips leading brand names
    private func formattedModel(_ model: String) -> String {
        let primaryModel = model.components(separatedBy: "/").first?.trimmingCharacters(in: .whitespaces) ?? model
        if let range = primaryModel.range(of: "Chromebook", options: .caseInsensitive) {
            return String(primaryModel[range.lowerBound...])
        }
        return primaryModel
    }

    /// Trims organizational unit path to start at active school code (e.g., /ES, /MD, /MS)
    private func formattedOU(_ ouPath: String) -> String {
        let targets = ["/ES", "/MD", "/MS", "/HS"]
        for target in targets {
            if let range = ouPath.range(of: target, options: .caseInsensitive) {
                return String(ouPath[range.lowerBound...])
            }
        }
        return ouPath
    }

    /// Color mappings for status caps
    private func statusColor(_ status: String) -> Color {
        switch status.uppercased() {
        case "ACTIVE": return .green
        case "DISABLED": return .red
        case "PROVISIONED": return .blue
        default: return .gray
        }
    }
}

// MARK: - Reusable Grid Label & Value Cells

struct GridLabel: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .bold()
            .foregroundColor(.secondary)
            .lineLimit(1)
            .gridColumnAlignment(.leading)
    }
}

struct GridValue: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .foregroundColor(.primary)
            .lineLimit(1)
            .truncationMode(.middle)
            .frame(maxWidth: .infinity, alignment: .leading)
            .gridColumnAlignment(.leading)
    }
}

#Preview {
    DeviceDetailView(device: .mock)
        .padding(20)
        .frame(width: 800)
}
