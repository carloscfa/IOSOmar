//
//  ButtonFilterView.swift
//  SW_OmarF
//
//  Created by silenGSR on 5/12/25.
//

import SwiftUI

struct BarButtonSearch: View {
    
    let onButtonTap: () -> Void
    var isSortedByAge: Bool = false
    
    var body: some View {
        
        Button {
            onButtonTap()
            
        } label: {
            Image(systemName: "magnifyingglass")
        }
    }
}

#Preview {
    let tap: () -> Void = {
        print("tapped button")
    }
    BarButtonSearch(onButtonTap: tap)
}
