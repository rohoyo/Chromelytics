//
//  SearchBarView.swift
//  Chromelytics
//
//  Created by Rudy Hoyo on 8/17/26.
//

import SwiftUI

struct SearchBarView: View {
    @Binding var searchText: String
    var onCommit: () -> Void = {}
    
    // Focus state to programmatically control text field focus
    @FocusState private var isFocused: Bool
    
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            
            TextField("Search Serial or Asset Tag", text: $searchText)
                .textFieldStyle(.plain)
                .font(.system(size: 14, weight: .medium))
                .focused($isFocused)
                .onSubmit {
                    onCommit()
                }
            
            if !searchText.isEmpty {
                Button(action: { searchText = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
            }
            
            // Interactive ⌘K Badge
            Button(action: { isFocused = true }) {
                HStack(spacing: 2) {
                    Image(systemName: "command")
                    Text("K")
                }
                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                .foregroundColor(.secondary)
                .padding(.vertical, 3)
                .padding(.horizontal, 6)
                .background(Color.gray.opacity(0.15))
                .cornerRadius(5)
            }
            .buttonStyle(.plain)
            // Binds global ⌘K command shortcut to focus the input field
            .keyboardShortcut("k", modifiers: .command)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color(.controlBackgroundColor))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(isFocused ? Color.accentColor : Color.gray.opacity(0.2), lineWidth: isFocused ? 1.5 : 1)
        )
        .animation(.default, value: isFocused)
    }
}

#Preview {
    SearchBarView(searchText: .constant(""))
        .padding(20)
        .frame(width: 500)
}
