//
//  SearchVMTest.swift
//  SW_OmarF
//
//  Created by silenGSR on 7/12/25.
//

import XCTest
@testable import SW_OmarF

@MainActor
final class SearchVMTests: XCTestCase {
    
    // MARK: - evaluateSearchText
    
    func test_evaluateSearchText_tooShort_showsAlertAndReturnsFalse() async {
        
        let vm = SearchVM(networkChecker: MockNetworkCheckerOK(),
                          searcher: MockPeopleFetcherSearcher(),
                          store: MockPeopleStore())
        
        let shortText = ""
        let result = vm.evaluateSearchText(shortText)
        
        XCTAssertFalse(result)
        XCTAssertTrue(vm.showNotEnoughtLength)
    }
    
    func test_evaluateSearchText_validLength_returnsTrueDoesNotShowAlert() async {
        
        let vm = SearchVM(networkChecker: MockNetworkCheckerOK(),
                          searcher: MockPeopleFetcherSearcher(),
                          store: MockPeopleStore())
        
        let text = String(repeating: "a", count: vm.minimumSearchLength)
        let result = vm.evaluateSearchText(text)
        
        XCTAssertTrue(result)
        XCTAssertFalse(vm.showNotEnoughtLength)
    }
    
    // MARK: - getFirstResult / getMextPage sin internet
    
    func test_getFirstResult_withoutInternet_setsShowNotInternetAndDoesNotRequest() async {
        
        let searcher = MockPeopleFetcherSearcher()
        
        let vm = SearchVM(networkChecker: MockNetworkCheckerFailure(),
                          searcher: searcher,
                          store: MockPeopleStore())
        
        vm.getFirstResult(search: "jar")
        
        XCTAssertTrue(vm.showNotInternet)
        XCTAssertNil(searcher.lastURL)   // do not call to searchPeople
        XCTAssertFalse(vm.isGettingData)
    }
    
    // MARK: - getFirstResult / getMextPage
    
    func test_getFirstResult_withInternet_successAndHasMorePages() async {
        
        let network = MockNetworkCheckerOK()
        let searcher = MockPeopleFetcherSearcher()
        let store = MockPeopleStore()
        
        let vm = SearchVM(networkChecker: network,
                          searcher: searcher,
                          store: store)
        
        let nameSearch: String = "jar"
        let nextURL = Constants.URLString.search + "\(nameSearch)&page=2"
        let initialSearch = Constants.URLString.search + nameSearch
        
        searcher.lastURL = initialSearch
        searcher.prepareNextPage(nextURL)
        
        let expectation = expectation(description: "search finished")

        vm.getFirstResult(search: nameSearch)
        
        Task {
            while vm.isGettingData {
                try? await Task.sleep(nanoseconds: 50_000_000)
            }
            expectation.fulfill()
        }
        
        await fulfillment(of: [expectation], timeout: 2.0)
        
        XCTAssertEqual(searcher.lastURL, initialSearch)
        
        XCTAssertEqual(store.savedPeople.count, 1)
        
        let hasPrefixNameSearched: Bool = {
            if let currentName = store.savedPeople.first?.name.uppercased() {
                return currentName.hasPrefix(nameSearch.uppercased())
            }
            return false
        }()
        
        XCTAssertTrue(hasPrefixNameSearched)
         
        XCTAssertTrue(vm.hasMorePages)
        XCTAssertFalse(vm.endResults)
        XCTAssertEqual(vm.nextPageUrl, nextURL)
        XCTAssertEqual(vm.nextPageUrl, searcher.pageToReturn?.next ?? "-")
        
        XCTAssertFalse(vm.isGettingData)
    }
    
    // MARK: - no more pages
    
    func test_getFirstResult_withInternet_noMorePages_setsEndResults() async {
        
        let network = MockNetworkCheckerOK()
        let searcher = MockPeopleFetcherSearcher()
        let store = MockPeopleStore()
        
        let vm = SearchVM(networkChecker: network,
                          searcher: searcher,
                          store: store)
        
        let searchPeople: String = "jar"
        
        let expectation = expectation(description: "search finished")
        
        vm.getFirstResult(search: searchPeople)
        
        Task {
            while vm.isGettingData {
                try? await Task.sleep(nanoseconds: 50_000_000)
            }
            expectation.fulfill()
        }
        
        await fulfillment(of: [expectation], timeout: 2.0)
        
        XCTAssertFalse(vm.hasMorePages)
        XCTAssertTrue(vm.endResults)
        XCTAssertEqual(vm.nextPageUrl, "")
    }
    
    // MARK: - Doble calls
    
    func test_getMextPage_whenAlreadyGettingData_doesNotRefetch() async {
        
        let network = MockNetworkCheckerOK()
        let searcher = MockPeopleFetcherSearcher()
        let store = MockPeopleStore()
        
        let vm = SearchVM(networkChecker: network,
                          searcher: searcher,
                          store: store)
        
        vm.nextPageUrl = Constants.URLString.search + "han"
        vm.isGettingData = true
        
        vm.getMextPage()
        
        XCTAssertNil(searcher.lastURL)
    }
}
