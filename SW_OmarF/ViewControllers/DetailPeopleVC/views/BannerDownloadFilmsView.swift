//
//  BannerDownloadFilmsView.swift
//  SW_OmarF
//
//  Created by silenGSR on 6/12/25.
//

import SwiftUI

struct BannerDownloadFilmsView: View {
    
    let onButtonTap: () -> Void
    var totalItems: Int
    
    var body: some View {
        VStack {
            
            Image(systemName: "exclamationmark.triangle")
                .font(Font.system(size: Constants.defaultPadding * 2))
                .foregroundStyle(.orange)
                .padding(.top, Constants.defaultPadding)
            
            Text("pcell_need_download_n_films.description".localized(param: totalItems))
                .multilineTextAlignment(.center)
                .font(.callout)
                .padding()
            
            Button("pcell_need_download_n_films.submit") {
                onButtonTap()
            }
            .padding(.bottom, Constants.defaultPadding)
        }
        .frame(maxWidth: .infinity)
        .background(
            
            RoundedRectangle(cornerRadius: Constants.cornerRadius,
                             style: .continuous)
            .fill(Color(.systemOrange.withAlphaComponent(0.2)))
            .stroke(Color.orange,
                    lineWidth: Constants.strokeWidth)
        )
    }
}

#Preview {
    let tap: () -> Void = {
        print("tapped button")
    }
    
    BannerDownloadFilmsView(onButtonTap: tap,
                            totalItems: 7)
}
