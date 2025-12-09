//
//  MainVMTest.swift
//  SW_OmarF
//
//  Created by silenGSR on 7/12/25.
//

import XCTest
@testable import SW_OmarF

@MainActor
final class MainVMTests: XCTestCase {
    
    func test_firstIntall_FALSE_internet() async {
        
        let vm = MainVM(networkChecker: MockNetworkCheckerFailure(),
                        peopleFetcher: MockPeopleFetcherSearcher(),
                        peopleStore: MockPeopleStore(),
                        appDataStore: MockAppDataStore())
        
        vm.evaluateFirstState()
        
        XCTAssertEqual(vm.state, .needinternet)
        XCTAssertFalse(vm.hasMorePages)
        XCTAssertFalse(vm.hasItems)
    }
    
    func test_firstIntall_state_before_download() async {
        
        let vm = MainVM(networkChecker: MockNetworkCheckerOK(),
                        peopleFetcher: MockPeopleFetcherSearcher(),
                        peopleStore: MockPeopleStore(),
                        appDataStore: MockAppDataStore())
        
        XCTAssertEqual(vm.state, .emptyView)
        
        vm.evaluateFirstState()
        
        XCTAssertEqual(vm.state, .loadingFirstData)
        
        XCTAssertFalse(vm.hasMorePages)
        XCTAssertFalse(vm.hasItems)
    }
    
    @MainActor
    func test_firstIntall_Load_TRUE_more_pages() async {
        
        let fetcher = MockPeopleFetcherSearcher()
        let store = MockPeopleStore()
        
        let vm = MainVM(networkChecker: MockNetworkCheckerOK(),
                        peopleFetcher: fetcher,
                        peopleStore: store,
                        appDataStore: MockAppDataStore())
        
        let nextPage = Constants.URLString.people + "?page=2"
        
        fetcher.prepareNextPage(nextPage)
        
        vm.evaluateFirstState()
        XCTAssertEqual(vm.state, .loadingFirstData)
        
        vm.firstLoad()
        vm.getItems()
        XCTAssertTrue(vm.isGettingData)
        
        let expectation = expectation(description: "fetch finished")
        Task {
            while vm.isGettingData {
                try? await Task.sleep(nanoseconds: 30_000_000)
            }
            expectation.fulfill()
        }
        await fulfillment(of: [expectation], timeout: 3.0)
        
        XCTAssertEqual(store.savedPeople.count, 1, "should save 1 item")
        
        vm.updateHasItems(fetcher.pageToReturn?.people.count ?? 0 > 0)
        
        XCTAssertTrue(vm.hasItems)
        XCTAssertTrue(vm.hasMorePages)
        XCTAssertEqual(vm.nextPageUrl, nextPage)
        
        
        vm.evaluateFirstState()
        XCTAssertEqual(vm.state, .showPeopleList)
    }
    
    func test_firstIntall_Load_FALSE_more_pages() async {
        
        let fetcher = MockPeopleFetcherSearcher()
        let store = MockPeopleStore()
        
        let vm = MainVM(networkChecker: MockNetworkCheckerOK(),
                        peopleFetcher: fetcher,
                        peopleStore: store,
                        appDataStore: MockAppDataStore())
        
        fetcher.prepareNextPage(nil)
        
        vm.evaluateFirstState()
        XCTAssertEqual(vm.state, .loadingFirstData)
        
        vm.firstLoad()
        XCTAssertTrue(vm.isGettingData)
        
        let expectation = expectation(description: "fetch finished")
        Task {
            while vm.isGettingData {
                try? await Task.sleep(nanoseconds: 50_000_000)
            }
            expectation.fulfill()
        }
        await fulfillment(of: [expectation], timeout: 7.0)
        
        XCTAssertEqual(store.savedPeople.count, 1)
        
        XCTAssertFalse(vm.hasMorePages)
        XCTAssertNil(vm.nextPageUrl)
        
        vm.updateHasItems(store.savedPeople.count > 0)
        XCTAssertTrue(vm.hasItems)
        
        vm.evaluateFirstState()
        XCTAssertEqual(vm.state, .showPeopleList)
    }
    
    func test_getItems_whenAlreadyGettingData_doesNotRefetch() async {
        
        let fetcher = MockPeopleFetcherSearcher()
        
        let vm = MainVM(networkChecker: MockNetworkCheckerOK(),
                        peopleFetcher: fetcher,
                        peopleStore: MockPeopleStore(),
                        appDataStore: MockAppDataStore())
        
        vm.isGettingData = true
        vm.nextPageUrl = Constants.URLString.people
        
        vm.getItems()
        
        XCTAssertNil(fetcher.lastURL)
        XCTAssertTrue(vm.isGettingData)
    }
}
