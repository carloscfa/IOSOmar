//
//  SearchVC.swift
//  SW_OmarF
//
//  Created by silenGSR on 1/12/25.
//

import SwiftUI
import SwiftData

struct SearchVC: View {
    
    @Environment(\.dismiss) private var dismiss
    
    @StateObject private var viewModel = SearchVM()
    
    @StateObject var navigation = Router()
    
    @State private var searchText = ""
    
    @Query(sort: \People.name, order: .forward)
    private var items: [People]
    
    var filteredItems: [People] {
        
        if searchText.isEmpty {
            return items
        } else {
            return items.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
    }
    
    var body: some View {
        
        NavigationStack(path: $navigation.path) {
            
            List {
                
                Section(header: Button {
                    
                    if viewModel.evaluateSearchText(searchText) {
                        hideKeyboard()
                        viewModel.getFirstResult(search: searchText)
                    }
                } label: {
                    Text("svc_from_api.submit")
                }
                    .frame(height: 40))
                {}
                
                Section(header: Text("svc_header_results")) {
                    
                    if filteredItems.count == 0 {
                        Text("svc_ask_server.title")
                            .multilineTextAlignment(.center)
                    }
                    
                    ForEach(filteredItems, id: \.self) { item in
                        PeopleCell(person: item).onTapGesture {
                            
                            print("tap-> \(item.name)")
                            navigation.push(.detail(item))
                            
                        }
                        .padding(.leading, 0)
                        .padding(.trailing, 0)
                    }
                    
                    if viewModel.hasMorePages {
                        
                        LoadingView()
                        
                            .onScrollVisibilityChange { isVisible in
                                
                                if isVisible {
                                    
                                    Task {
                                        
                                        try await Task.sleep(nanoseconds: 200_000_000)
                                        
                                        viewModel.getMextPage()
                                    }
                                }
                            }
                    }
                }
            }
            .searchable(text: $searchText,
                        placement: .navigationBarDrawer(displayMode: .always),
                        prompt: "svc_placeHolder_search")
            
            .onChange(of: searchText) { oldValue, newValue in
                viewModel.hasMorePages = false
            }
            
            .navigationTitle("svcTitle")
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.title3)
                    }
                    .accessibilityIdentifier(AccessibilityKey.searchDismissButton.rawValue)
                }
            }
            .environmentObject(navigation)
            .navigationDestination(for: Destino.self) { d in
                navigation.view(for: d)
            }
        }
        .accessibilityIdentifier(AccessibilityKey.rootSearchVC.rawValue)
        
        .noInternetAlert(isPresented: $viewModel.showNotInternet)
        .alertWith(title: "al_min_search.title".localized,
                   message: "al_min_search.description".localized(param: viewModel.minimumSearchLength),
                   isPresented: $viewModel.showNotEnoughtLength)
        .alertWith(title: "al_no_results.title".localized,
                   message: "al_no_results.description".localized,
                   isPresented: $viewModel.endResults)
        .alert(isPresented: $viewModel.showErrorScreen) {
            Alert(
                title: Text("apiError_title"),
                message: Text(viewModel.currentError?.customErrorDescription ?? "gErrorDescription"),
                dismissButton: .default(Text("gOK")) {
                    viewModel.currentError = nil
                    viewModel.showErrorScreen = false
                }
            )
        }
    }
}

#Preview {
    SearchVC()
}
