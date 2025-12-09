//
//  MainNeedInternetView.swift
//  SW_OmarF
//
//  Created by silenGSR on 5/12/25.
//

import SwiftUI

struct MainNeedInternetView: View {
    
    let onButtonTap: () -> Void
    
    var body: some View {
        VStack {
            Text("mvc_internet_required")
                .multilineTextAlignment(.center)
                .font(.title)
                .padding()
            
            Button("mvc_internet_required.submit") {
                onButtonTap()
            }
            .padding()
            .background(Color.blue)
            .foregroundColor(.white)
            .cornerRadius(8)
            .accessibilityIdentifier(AccessibilityKey.mainButtonTryAgain.rawValue)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier(AccessibilityKey.mainNotInternetView.rawValue)
        
    }
}

#Preview {
    
    let tap: () -> Void = {
        print("tapped button")
    }
    
    MainNeedInternetView(onButtonTap: tap)
}
