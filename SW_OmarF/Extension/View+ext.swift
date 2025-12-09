//
//  View+ext.swift
//  SW_OmarF
//
//  Created by silenGSR on 2/12/25.
//

import SwiftUI

extension View {
    func noInternetAlert(isPresented: Binding<Bool>) -> some View {
        
        self.alert("al_no_internet.title",
                   isPresented: isPresented) {
            Button("gOK", role: .cancel) {
                isPresented.wrappedValue = false
            }
            
        } message: {
            Text("al_no_internet.description")
        }
    }
    
    func alertWith(title: String, message: String, isPresented: Binding<Bool>) -> some View {
        self.alert(title,
                   isPresented: isPresented) {
            Button("gOK", role: .cancel) {
                isPresented.wrappedValue = false
            }
        } message: {
            Text(message)
        }
    }
    
    func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder),
                                        to: nil, from: nil, for: nil)
    }
}
