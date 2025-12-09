//
//  LoadingView.swift
//  SW_OmarF
//
//  Created by silenGSR on 5/12/25.
//

import SwiftUI

struct LoadingView: View {
    
    var text: String? = nil
    
    var body: some View {
        VStack {
            if let title = text {
                Text(title.localized)
                    .font(.callout)
                    .multilineTextAlignment(.center)
                    .padding()
            }
            
            ProgressView()
                .scaleEffect(1.6)
                .padding()
                .frame(maxWidth: .infinity, alignment: .center)
        }
    }
}

#Preview {
    let text: String? = "text example"
    LoadingView(text: text)
}
