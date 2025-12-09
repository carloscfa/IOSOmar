//
//  SwiftDataManager.swift
//  SW_OmarF
//
//  Created by silenGSR on 5/12/25.
//

import SwiftData
import Foundation

@MainActor
final class DatabaseManager {
    
    static let shared = DatabaseManager()
    
    let container: ModelContainer
    var context: ModelContext {
        container.mainContext
    }
    
    private init() {
        
        let schema = Schema([
            People.self,
            Film.self
        ])
        
        let fileManager = FileManager.default
        
        do {
            
            let supportURL = try fileManager.url(
                for: .applicationSupportDirectory,
                in: .userDomainMask,
                appropriateFor: nil,
                create: true)
            
            let storeURL = supportURL.appending(path: "sw_7_default.store")
            
            let config = ModelConfiguration(schema: schema, url: storeURL)
            
            do {
                
                container = try ModelContainer(for: schema, configurations: config)
                
            } catch {
                
                try? fileManager.removeItem(at: storeURL)
                
                AppData.nextPeoplePage = nil
                
                do {
                    
                    container = try ModelContainer(for: schema, configurations: config)
                }
                catch {
                    
                    fatalError("should not happen becouse file is not created: \(error)")
                }
            }
            
        } catch {
            fatalError("device has not support folder or other issue: \(error)")
        }
    }
    
    func deleteAllData() -> Bool {
        do {
            
            let allPeople = try context.fetch(FetchDescriptor<People>())
            let allFilms = try context.fetch(FetchDescriptor<Film>())
            
            allPeople.forEach { context.delete($0) }
            allFilms.forEach { context.delete($0) }
            
            AppData.nextPeoplePage = nil
            
            try context.save()
            
            print("All db removed")
            return true
            
        } catch {
            print("Error on remove: \(error)")
            return false
        }
    }
}
