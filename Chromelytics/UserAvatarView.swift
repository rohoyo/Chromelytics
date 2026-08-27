//
//  UserAvatarView.swift
//  Chromelytics
//
//  Created by Rudy Hoyo on 8/17/26.
//

import SwiftUI

struct UserAvatarView: View {
    var initials: String = "RH"
    var imageName: String? = nil // Set to asset image name if available
    var size: CGFloat = 32
    
    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            // Avatar Circle
            Group {
                if let imageName = imageName {
                    Image(imageName)
                        .resizable()
                        .scaledToFill()
                } else {
                    Circle()
                        .fill(Color.accentColor.gradient)
                        .overlay(
                            Text(initials)
                                .font(.system(size: size * 0.4, weight: .bold))
                                .foregroundColor(.white)
                        )
                }
            }
            .frame(width: size, height: size)
            .clipShape(Circle())
            
            // Online Status Dot
            Circle()
                .fill(Color.green)
                .frame(width: size * 0.28, height: size * 0.28)
                .overlay(
                    Circle()
                        .stroke(Color(.windowBackgroundColor), lineWidth: 1.5)
                )
        }
    }
}

#Preview {
    UserAvatarView()
        .padding(20)
}
