//
//  GoogleOAuthManager.swift
//  Chromelytics
//
//  Created by Rudy Hoyo on 8/26/26.
//

import Foundation
import AuthenticationServices
import CryptoKit

@Observable
class GoogleOAuthManager: NSObject, ASWebAuthenticationPresentationContextProviding {
    var accessToken: String? = nil
    var isAuthenticated: Bool = false
    var userEmail: String? = nil
    
    // Google Cloud Console Client ID
    private let clientID = "528116287023-qpntsk746g7l9vkb2pbu117du82fk6q8.apps.googleusercontent.com"
    
    // Computes reversed URL Scheme: com.googleusercontent.apps.528116287023-15kdhaoh0ldpg0bdsajfacaeor5e6ak1
    private var reversedClientID: String {
        let prefix = clientID.replacingOccurrences(of: ".apps.googleusercontent.com", with: "")
        return "com.googleusercontent.apps.\(prefix)"
    }
    
    private var redirectURI: String {
        "\(reversedClientID):/oauth2redirect"
    }
    
    private let scopes = "https://www.googleapis.com/auth/admin.directory.device.chromeos.readonly email"
    private var codeVerifier: String = ""
    
    func signIn() async throws {
        codeVerifier = generateCodeVerifier()
        let codeChallenge = generateCodeChallenge(from: codeVerifier)
        
        var components = URLComponents(string: "https://accounts.google.com/o/oauth2/v2/auth")!
        components.queryItems = [
            URLQueryItem(name: "client_id", value: clientID),
            URLQueryItem(name: "redirect_uri", value: redirectURI),
            URLQueryItem(name: "response_type", value: "code"),
            URLQueryItem(name: "scope", value: scopes),
            URLQueryItem(name: "code_challenge", value: codeChallenge),
            URLQueryItem(name: "code_challenge_method", value: "S256"),
            URLQueryItem(name: "prompt", value: "select_account")
        ]
        
        guard let authURL = components.url else { throw URLError(.badURL) }
        
        print("--- OAUTH DEBUG ---")
        print("Auth URL: \(authURL.absoluteString)")
        print("Expected Callback Scheme: \(reversedClientID)")
        print("-------------------")
        
        let scheme = reversedClientID
        let authCode = try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<String, Error>) in
            let session = ASWebAuthenticationSession(
                url: authURL,
                callbackURLScheme: scheme
            ) { callbackURL, error in
                if let error = error {
                    print("ASWebAuthentication Error: \(error.localizedDescription)")
                    continuation.resume(throwing: error)
                    return
                }
                
                guard let callbackURL = callbackURL,
                      let urlComponents = URLComponents(url: callbackURL, resolvingAgainstBaseURL: false),
                      let code = urlComponents.queryItems?.first(where: { $0.name == "code" })?.value else {
                    print("Failed to parse auth code from callback URL: \(String(describing: callbackURL))")
                    continuation.resume(throwing: URLError(.badServerResponse))
                    return
                }
                
                print("Successfully received Auth Code!")
                continuation.resume(returning: code)
            }
            
            session.presentationContextProvider = self
            session.start()
        }
        
        try await exchangeCodeForToken(code: authCode)
    }
    
    private func exchangeCodeForToken(code: String) async throws {
        var request = URLRequest(url: URL(string: "https://oauth2.googleapis.com/token")!)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        // Explicitly construct application/x-www-form-urlencoded body
        var components = URLComponents()
        components.queryItems = [
            URLQueryItem(name: "client_id", value: clientID),
            URLQueryItem(name: "code", value: code),
            URLQueryItem(name: "code_verifier", value: codeVerifier),
            URLQueryItem(name: "grant_type", value: "authorization_code"),
            URLQueryItem(name: "redirect_uri", value: redirectURI)
        ]
        
        // Percent-encode body parameters
        request.httpBody = components.query?.data(using: .utf8)
        
        print("--- TOKEN EXCHANGE DEBUG ---")
        print("Sending Token Request to Google...")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        if let rawResponseBody = String(data: data, encoding: .utf8) {
            print("Google Response: \(rawResponseBody)")
        }
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            let errorText = String(data: data, encoding: .utf8) ?? "Unknown response error"
            throw NSError(domain: "OAuthError", code: (response as? HTTPURLResponse)?.statusCode ?? 400, userInfo: [NSLocalizedDescriptionKey: errorText])
        }
        
        let tokenResponse = try JSONDecoder().decode(OAuthTokenResponse.self, from: data)
        
        await MainActor.run {
            self.accessToken = tokenResponse.access_token
            self.isAuthenticated = true
            print("Successfully obtained Access Token!")
        }
    }
    
    // MARK: - ASWebAuthentication Presentation Anchor
    func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
        NSApplication.shared.windows.first { $0.isKeyWindow } ?? NSWindow()
    }
    
    // MARK: - PKCE Helper Functions
    private func generateCodeVerifier() -> String {
        var buffer = [UInt8](repeating: 0, count: 32)
        _ = SecRandomCopyBytes(kSecRandomDefault, buffer.count, &buffer)
        return Data(buffer).base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }
    
    private func generateCodeChallenge(from verifier: String) -> String {
        guard let data = verifier.data(using: .utf8) else { return "" }
        let hash = SHA256.hash(data: data)
        return Data(hash).base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }
}

private struct OAuthTokenResponse: Decodable {
    let access_token: String
    let expires_in: Int
    let token_type: String
}
