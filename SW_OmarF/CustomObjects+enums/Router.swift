//
//  Router.swift
//  SW_OmarF
//
//  Created by silenGSR on 1/12/25.
//

import SwiftUI
import Combine

final class Router: ObservableObject {
    @Published var path = NavigationPath()
    
    func modal(_ d: Destino) { }
    func push(_ d: Destino) { path.append(d) }
    func pop() { if !path.isEmpty { path.removeLast() }}
    func reset() { path = NavigationPath() }
    
    @ViewBuilder
    func view(for dest: Destino) -> some View {
        switch dest {
            
        case .detail(let person):
            DetailPeopleVC(person: person)
            
        case .search:
            SearchVC(navigation: self)
        }
    }
}

enum Destino: Hashable {
    case detail(People)
    case search
}


