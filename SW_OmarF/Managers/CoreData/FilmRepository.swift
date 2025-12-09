//
//  PeopleRepository.swift
//  SW_OmarF
//
//  Created by silenGSR on 6/12/25.
//

import SwiftData

class FilmRepository {
    
    static func saveFilm(_ film: Film?) async throws {
        
        guard let film = film else { return }
        try await saveFilms([film])
    }
    
    static func saveFilms(_ films: [Film]) async throws {
        
        if !films.isEmpty {
            
            let context = DatabaseManager.shared.context
            
            films.forEach { item in
                
                context.insert(item)
            }
            
            try context.save()
        }
    }
}
