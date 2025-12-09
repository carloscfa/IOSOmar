//
//  APIHelper.swift
//  SW_OmarF
//
//  Created by silenGSR on 1/12/25.
//

import Foundation
import SwiftData

struct PeoplePage {
    var next: String?
    let people: [People]
}

struct FilmsPage {
    let next: String?
    let films: [Film]
}

class APIHelper {
    
    // MARK: People objets
    
    static func fetchPeople(from urlString: String) async throws -> PeoplePage {
        
        let json = try await APIManager.getJsonAsync(urlString: urlString)
        
        let results = (json["results"] as? [[String: Any]]) ?? []
        let people: [People] = results.compactMap { People(json: $0) }
        let next: String? = json.string("next")
        
        return PeoplePage(next: next, people: people)
    }
    
    /// For now the method could be the same as regular FetchPeple, becouse we only replace the URL,
    ///  but we will created the specific method just in case, if at  future we need to use other APINanager or whatever.
    /// We will keep separate methods, and dont broke any fetchPeople
    static func fetchSearchPeople(from urlString: String) async throws -> PeoplePage {
        
        try await fetchPeople(from: urlString)
    }
    
    // MARK: Films objets
    
    @discardableResult
    static func fetchFilm (from urlString: String) async throws -> Film? {
        
        let json = try await APIManager.getJsonAsync(urlString: urlString)
        return Film(json: json)
    }
    
    static func fetchFilmsGroup(from urls: [String],
                                onEachFilm: @escaping (Film)
                                async -> Void) async {
        
        await withTaskGroup(of: Void.self) { group in
            
            for url in urls {
                group.addTask {
                    
                    guard let film = try? await fetchFilm(from: url) else {
                        return
                    }
                    
                    await onEachFilm(film)
                }
            }
        }
    }
}
