//
//  ButtonFilterView.swift
//  SW_OmarF
//
//  Created by silenGSR on 5/12/25.
//

import SwiftUI

struct BarButtonFilterView: View {
    
    let onButtonTap: () -> Void
    var isSortedByAge: Bool = false
    
    var body: some View {
        
        Button {
            
            onButtonTap()
            
        } label: {
            Image(systemName: isSortedByAge ? "line.3.horizontal.decrease.circle.fill" : "line.3.horizontal.decrease.circle")
        }
    }
}

#Preview {
    let tap: () -> Void = {
        print("tapped button")
    }
    BarButtonFilterView(onButtonTap: tap, isSortedByAge: true)
}
