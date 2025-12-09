//
//  PeopleRepository.swift
//  SW_OmarF
//
//  Created by silenGSR on 6/12/25.
//

import SwiftData

class PeopleRepository {
    
    static func savePeople(_ people: [People]) async throws {
        
        if !people.isEmpty {
            
            let context = DatabaseManager.shared.context
            
            people.forEach { item in
                
                context.insert(item)
            }
            
            try context.save()
        }
    }
}
