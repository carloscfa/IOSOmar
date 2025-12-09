//
//  MainVM.swift
//  SW_OmarF
//
//  Created by silenGSR on 1/12/25.
//

import SwiftUI
import SwiftData

import Alamofire
import Combine

enum MainState {
    
    case emptyView
    case loadingFirstData
    case needinternet
    case showPeopleList
}

class MainVM: ObservableObject {
    
    @Published var state: MainState  = .emptyView
    
    @Published var showSearhVC = false
    @Published var showNotInternet = false
    @Published var hasMorePages: Bool = false
    
    @Published var currentError: Error?
    @Published var showErrorScreen: Bool = false
    
    var hasItems: Bool = false
    var isGettingData: Bool = false
    var isSortedByAge: Bool = false
    var nextPageUrl: String?
    
    let networkChecker: NetworkStatusChecking
    private let peopleFetcher: PeopleFetchingSearching
    private let peopleStore: PeopleStoring
    private var appDataStore: AppDataStoring
    
    init(networkChecker: NetworkStatusChecking = DefaultNetworkStatusChecker(),
         peopleFetcher: PeopleFetchingSearching = DefaultPeopleFetcherSearcher(),
         peopleStore: PeopleStoring = DefaultPeopleStore(),
         appDataStore: AppDataStoring = DefaultAppDataStore()) {
        
        self.networkChecker = networkChecker
        self.peopleFetcher = peopleFetcher
        self.peopleStore = peopleStore
        self.appDataStore = appDataStore
        
        nextPageUrl = appDataStore.nextPeoplePage
        hasMorePages = nextPageUrl != nil
    }
    
    func updateHasItems(_ value: Bool) {
        hasItems = value
    }
    
    func evaluateFirstState() {
        
        if !hasItems {
            
            if networkChecker.hasInternetConnection() {
                state = .loadingFirstData
                firstLoad()
            }
            else {
                state = .needinternet
            }
        }
        else {
            state = .showPeopleList
        }
    }
    
    func firstLoad() {
        
        nextPageUrl = Constants.URLString.people
        getItems()
    }
    
    func getItems() {
        
        if isGettingData {
            return
        }
        
        if !networkChecker.hasInternetConnection() {
            handlerError(ApiError(.notInternet))
            return
        }
        
        guard let nextPageUrl = nextPageUrl,
              !nextPageUrl.isEmpty else {
            isGettingData = false
            hasMorePages = false
            return
        }
        
        isGettingData = true
        
        Task { [weak self] in
            
            guard let wself = self else { return }
            
            do {
                let page = try await wself.peopleFetcher.fetchSearchPeople(from: nextPageUrl)
                try await wself.peopleStore.savePeople(page.people)
                
                self?.handlerNextPage(urlString: page.next)
                
            } catch {
                self?.isGettingData = false
                print("Error:", error)
            }
        }
    }
    
    //private
    func handlerError(_ error: Error) {
        
        self.isGettingData = false
        
        self.currentError = error
        self.showErrorScreen = true
    }
    
    func handlerNextPage(urlString: String?) {
        
        self.isGettingData = false
        
        guard let nextPage = urlString,
              let _ = URL(string: nextPage) else {
            
            self.nextPageUrl = nil
            self.hasMorePages = false
            
            return
        }
        
        self.nextPageUrl = nextPage
        self.hasMorePages = true
        appDataStore.nextPeoplePage = nextPage
    }
}
