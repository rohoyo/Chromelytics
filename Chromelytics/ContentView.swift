//
//  ContentView.swift
//  Chromelytics
//
//  Created by Rudy Hoyo on 8/17/26.
//

import SwiftUI

struct ContentView: View {
    @State private var viewModel = ChromebookViewModel()
    @State private var authManager = GoogleOAuthManager()
    @State private var searchText: String = ""

    var body: some View {
        VStack(spacing: 12) {
            // Header Search & User Status Bar
            HStack(spacing: 12) {
                SearchBarView(searchText: $searchText) {
                    performSearch()
                }
                
                Button(action: {
                    Task { try? await authManager.signIn() }
                }) {
                    UserAvatarView(initials: authManager.isAuthenticated ? "RH" : "?")
                }
                .buttonStyle(.plain)
            }
            
            Divider()
            
            // Dynamic State Rendering: Error, Loading, or Device Card
            if let error = viewModel.errorMessage {
                VStack(spacing: 6) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.title)
                        .foregroundColor(.orange)
                    Text(error)
                        .font(.callout)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity, minHeight: 180)
            } else if viewModel.isLoading {
                VStack(spacing: 8) {
                    ProgressView()
                    Text("Fetching device info...")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, minHeight: 180)
            } else {
                DeviceDetailView(device: viewModel.device)
            }
            
            Divider()
            
            // Clean Action Buttons Component
            ActionButtonsGridView(device: viewModel.device)
        }
        .padding(16)
        .frame(minWidth: 800, maxWidth: .infinity)
    }

    // MARK: - Actions
    private func performSearch() {
        Task {
            if let token = authManager.accessToken {
                await viewModel.fetchDevice(query: searchText, accessToken: token)
            } else {
                do {
                    try await authManager.signIn()
                    if let newToken = authManager.accessToken {
                        await viewModel.fetchDevice(query: searchText, accessToken: newToken)
                    }
                } catch {
                    viewModel.errorMessage = "Authentication required to perform search."
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
