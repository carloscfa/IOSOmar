//
//  MockTests.swift
//  SW_OmarF
//
//  Created by silenGSR on 7/12/25.
//

import XCTest
@testable import SW_OmarF

// MARK: - MainVC mocks

final class MockNetworkCheckerOK: NetworkStatusChecking {
    
    var hasInternet = true
    func hasInternetConnection() -> Bool { hasInternet }
}

final class MockNetworkCheckerFailure: NetworkStatusChecking {
    
    var hasInternet = false
    func hasInternetConnection() -> Bool { hasInternet }
}

final class MockPeopleFetcherSearcher: PeopleFetchingSearching {
    
    var lastURL: String?
    var pageToReturn: PeoplePage?
    var errorToThrow: Error?
    
    func fetchSearchPeople(from url: String) async throws -> PeoplePage {
        if let errorToThrow { throw errorToThrow }
        guard let pageToReturn else {
            fatalError("Configura pageToReturn antes de llamar a getItems()")
        }
        return pageToReturn
    }
    
    func prepareNextPage(_ page: String?) {
          pageToReturn = PeoplePage(next: page, people: [People.mockPeople()])
      }
}

@MainActor
final class MockPeopleStore: PeopleStoring {
    
    var savedPeople: [People] = []
    func savePeople(_ people: [People]) async throws {
        
        people.forEach { item in
            savedPeople.append(item)
        }
    }

}

final class MockAppDataStore: AppDataStoring {
    
    var nextPeoplePage: String?
}
