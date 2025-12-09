//
//  SearchVM.swift
//  SW_OmarF
//
//  Created by silenGSR on 2/12/25.
//

import SwiftData
import Foundation

import Alamofire
import Combine

class SearchVM: ObservableObject {
    
    var isGettingData: Bool = false
    @Published var hasMorePages: Bool = false
    @Published var endResults: Bool = false
    
    @Published var showNotInternet: Bool = false
    @Published var showNotEnoughtLength: Bool = false
    
    @Published var currentError: Error?
    @Published var showErrorScreen: Bool = false
    
    let minimumSearchLength: Int = 2
    
    var nextPageUrl: String = ""
    
    let networkChecker: NetworkStatusChecking
    let searcher: PeopleFetchingSearching
    let store: PeopleStoring
    
    init(networkChecker: NetworkStatusChecking = DefaultNetworkStatusChecker(),
         searcher: PeopleFetchingSearching = DefaultPeopleFetcherSearcher(),
         store: PeopleStoring = DefaultPeopleStore()) {
        
        self.networkChecker = networkChecker
        self.searcher = searcher
        self.store = store
    }
    
    func getFirstResult(search: String) {
        nextPageUrl = Constants.URLString.search + search
        getMextPage()
    }
    
    func getMextPage() {
        getItems()
    }
    
    private func getItems() {
        
        if !networkChecker.hasInternetConnection() {
            showNotInternet = true
            return
        }
        
        if isGettingData {
            return
        }
        
        isGettingData = true
        
        
        Task {@MainActor [weak self] in
            
            guard let wself = self else { return }
            
            do {
                
                let page = try await wself.searcher.fetchSearchPeople(from: wself.nextPageUrl)
                try await self?.store.savePeople(page.people)
                self?.handlerNextPage(urlString: page.next)
                
            } catch let error {

                self?.handlerError(error)
            }
        }
    }
    
    private func handlerError(_ error: Error) {
        
        self.isGettingData = false
        
        self.currentError = error
        self.showErrorScreen = true
    }
    
    private func handlerNextPage(urlString: String?) {
        
        self.isGettingData = false
        
        guard let nextPage = urlString,
              let _ = URL(string: nextPage) else {
            
            self.nextPageUrl = ""
            self.hasMorePages = false
            self.endResults = true
            return
        }
        
        self.nextPageUrl = nextPage
        self.hasMorePages = true
        self.endResults = false
    }
    
    func evaluateSearchText(_ text: String) -> Bool {
        
        if text.count < minimumSearchLength {
            
            showNotEnoughtLength = true
            return false
        }
        
        return true
    }
}
