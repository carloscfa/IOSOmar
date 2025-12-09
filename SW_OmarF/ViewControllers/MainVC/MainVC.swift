//
//  MainVC.swift
//  SW_OmarF
//
//  Created by silenGSR on 1/12/25.
//

import SwiftUI
import SwiftData

struct MainVC: View {
    
    @AppStorage("appTheme") private var appThemeRaw: String = AppData.appearance
    
    
    @StateObject private var viewModel: MainVM
    @StateObject var navigation = Router()
    
    @Query(sort: \People.sortIdentifier, order: .forward)
    private var data: [People]
    @State private var items: [People] = []
    
    init(viewModel: MainVM = MainVM()) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        
        NavigationStack(path: $navigation.path) {
            
            switch viewModel.state {
                
            case .emptyView:
                
                LoadingView()
                
            case .loadingFirstData:
                
                LoadingView(text: "mvc_loading_init_data")
                
            case .needinternet:
                
                MainNeedInternetView {
                    
                    if viewModel.networkChecker.hasInternetConnection() {
                        viewModel.state = .loadingFirstData
                        viewModel.firstLoad()
                    }
                    else {
                        viewModel.state = .needinternet
                        viewModel.showNotInternet = true
                    }
                }
                
            case .showPeopleList:
                
                ScrollView {
                    
                    ForEach(items) { item in
                        
                        PeopleCell(person: item).onTapGesture {
                            
                            navigation.push(.detail(item))
                        }
                        .padding(.leading, Constants.defaultPadding)
                        .padding(.trailing, Constants.defaultPadding)
                        
                        LineDividerView()
                    }
                    .accessibilityIdentifier(AccessibilityKey.mainListPeopleView.rawValue)
                    
                    if viewModel.hasMorePages {
                        
                        LoadingView()
                            .onScrollVisibilityChange { isVisible in
                                
                                if isVisible {
                                    viewModel.getItems()
                                }
                            }
                    }
                }
                
                
                .sheet(isPresented: $viewModel.showSearhVC) {
                    SearchVC()
                        .onDisappear {
                            self.viewModel.showSearhVC = false
                        }
                }
                
                .environmentObject(navigation)
                
                
                .toolbar {
                    
                    ToolbarItem(placement: .navigationBarLeading) {
                        
                        Menu {
                            
                            ForEach(AppAppearance.allCases) { appearance in
                                
                                Button {
                                    
                                    appThemeRaw = appearance.rawValue
                                    AppData.appearance = appThemeRaw
                                } label: {
                                    
                                    Label(appearance.displayTitle, systemImage: appearance.systemImage)
                                }
                            }
                            
#if DEBUG
                            
                            Button(role: .destructive) {
                                
                                let success: Bool = DatabaseManager.shared.deleteAllData()
                                
                                if success {
                                    self.viewModel.updateHasItems(false)
                                    self.viewModel.evaluateFirstState()
                                }
                                
                            } label: {
                                Label("mcv_delete_all_data", systemImage: "trash")
                            }
#endif
                        } label: {
                            Image(systemName: "gear")
                                .font(.system(size: 20))
                        }
                    }
                    
                    
                    ToolbarItem(placement: .navigationBarTrailing) {
                        HStack(spacing: 16) {
                            
                            BarButtonFilterView(onButtonTap: {
                                
                                viewModel.isSortedByAge.toggle()
                                applySort()
                                
                            }, isSortedByAge: viewModel.isSortedByAge)
                            
                            BarButtonSearch {
                                viewModel.showSearhVC = true
                            }
                            .accessibilityIdentifier(AccessibilityKey.mainButtonSearch.rawValue)
                        }
                    }
                }
                .navigationTitle("mvcTitle")
                .navigationDestination(for: Destino.self) { d in
                    navigation.view(for: d)
                }
            }
        }
        
        .onAppear {
            applySort()
            viewModel.updateHasItems(!data.isEmpty)
            viewModel.evaluateFirstState()
        }
        
        .onChange(of: data, { oldValue, newValue in
            viewModel.updateHasItems(!newValue.isEmpty)

            viewModel.evaluateFirstState()
            applySort()
        })
        
        .accessibilityIdentifier(AccessibilityKey.rootMainVC.rawValue)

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
        
        .noInternetAlert(isPresented: $viewModel.showNotInternet)
    }
    
    private func applySort() {
        if viewModel.isSortedByAge {
            items = data.sorted { $0.age < $1.age }
        } else {
            items = data
        }
    }
}

#Preview {
    MainVC()
        .modelContainer(for: People.self, inMemory: false)
}
