//
//  Testeables.swift
//  SW_OmarF
//
//  Created by silenGSR on 7/12/25.
//

protocol NetworkStatusChecking {
    func hasInternetConnection() -> Bool
}


protocol PeopleFetchingSearching {
    func fetchSearchPeople(from url: String) async throws -> PeoplePage
}

protocol AppDataStoring {
    var nextPeoplePage: String? { get set }
}

struct DefaultNetworkStatusChecker: NetworkStatusChecking {
    func hasInternetConnection() -> Bool {
        APIManager.hasInternetConnection()
    }
}

struct DefaultPeopleFetcherSearcher: PeopleFetchingSearching {
    func fetchSearchPeople(from url: String) async throws -> PeoplePage {
        try await APIHelper.fetchPeople(from: url)
    }
}

struct DefaultAppDataStore: AppDataStoring {
    var nextPeoplePage: String? {
        get { AppData.nextPeoplePage }
        set { AppData.nextPeoplePage = newValue }
    }
}

// MARK: - Common VC

protocol PeopleStoring {
    func savePeople(_ people: [People]) async throws
}

struct DefaultPeopleStore: PeopleStoring {
    func savePeople(_ people: [People]) async throws {
        try await PeopleRepository.savePeople(people)
    }
}
