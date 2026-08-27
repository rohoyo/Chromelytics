//
//  ChromebookViewModel.swift
//  Chromelytics
//
//  Created by Rudy Hoyo on 8/26/26.
//

import Foundation

@MainActor
@Observable
final class ChromebookViewModel {
    // MARK: - Published UI States
    var device: ChromeDevice = .mock
    var isLoading: Bool = false
    var errorMessage: String? = nil
    
    // MARK: - API Actions
    /// Fetches ChromeOS device information by serial number or asset tag query.
    func fetchDevice(query: String, accessToken: String) async {
        let cleanQuery = query.trimmed()
        guard !cleanQuery.isEmpty else { return }
        
        self.isLoading = true
        self.errorMessage = nil
        
        do {
            // Automatically determine search parameter type (Asset Tag vs. Serial Number)
            let isNumeric = cleanQuery.rangeOfCharacter(from: CharacterSet.decimalDigits.inverted) == nil
            let searchQuery = isNumeric ? "asset_id:\(cleanQuery)" : "id:\(cleanQuery)"
            
            guard let encodedQuery = searchQuery.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
                  let url = URL(string: "https://admin.googleapis.com/admin/directory/v1/customer/my_customer/devices/chromeos?query=\(encodedQuery)") else {
                throw URLError(.badURL)
            }
            
            var request = URLRequest(url: url)
            request.httpMethod = "GET"
            request.addValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
            
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                let errorText = String(data: data, encoding: .utf8) ?? "Unknown server error"
                throw NSError(domain: "GoogleAPI", code: (response as? HTTPURLResponse)?.statusCode ?? 500, userInfo: [NSLocalizedDescriptionKey: errorText])
            }
            
            let decodedResponse = try JSONDecoder().decode(GoogleChromeOSListResponse.self, from: data)
            
            guard let fetchedDevice = decodedResponse.chromeosdevices?.first else {
                throw NSError(domain: "Chromelytics", code: 404, userInfo: [NSLocalizedDescriptionKey: "No Chromebook found matching '\(cleanQuery)'"])
            }
            
            self.device = fetchedDevice.toDomainModel()
            self.isLoading = false
            
        } catch {
            self.errorMessage = error.localizedDescription
            self.isLoading = false
        }
    }
}

// MARK: - Private API Decodable Data Transfer Objects (DTO)

private struct GoogleChromeOSListResponse: Decodable {
    let chromeosdevices: [GoogleChromeDevice]?
}

private struct GoogleChromeDevice: Decodable {
    let deviceId: String
    let serialNumber: String
    let annotatedAssetId: String?
    let status: String
    let model: String?
    let osVersion: String?
    let orgUnitPath: String?
    let lastSync: String?
    let lastKnownNetwork: [NetworkInfo]?
    let recentUsers: [RecentUser]?
    
    struct NetworkInfo: Decodable {
        let ipAddress: String?
    }
    
    struct RecentUser: Decodable {
        let email: String?
    }
    
    /// Maps raw Google API JSON schema to our app's domain model.
    func toDomainModel() -> ChromeDevice {
        ChromeDevice(
            id: deviceId,
            serialNumber: serialNumber,
            assetTag: annotatedAssetId ?? "N/A",
            status: status,
            model: model ?? "Unknown Chromebook",
            osVersion: osVersion ?? "N/A",
            orgUnitPath: orgUnitPath ?? "/",
            lastSync: lastSync ?? "",
            ipAddress: lastKnownNetwork?.first?.ipAddress ?? "N/A",
            recentUser: recentUsers?.first?.email ?? "N/A"
        )
    }
}

extension String {
    func trimmed() -> String {
        self.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
