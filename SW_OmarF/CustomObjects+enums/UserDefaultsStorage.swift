//
//  UserDefaultsStorage.swift
//  SW_OmarF
//
//  Created by silenGSR on 6/12/25.
//

import Foundation

protocol AnyOptional {
    var isNil: Bool { get }
}

extension Optional: AnyOptional {
    var isNil: Bool { self == nil }
}

@propertyWrapper
struct UserDefaultsStorage<T> {
    
    private let key: String
    private let defaultValue: T
    
    init(key: String, defaultValue: T) {
        
        self.key = key
        self.defaultValue = defaultValue
    }
    
    var wrappedValue: T {
        
        get {
            return UserDefaults.standard.object(forKey: key) as? T ?? defaultValue
        }
        
        set {
            
            if let value = newValue as? AnyOptional, value.isNil {
                UserDefaults.standard.removeObject(forKey: key)
                UserDefaults.standard.synchronize()
                return
            }
            
            UserDefaults.standard.set(newValue, forKey: key)
            UserDefaults.standard.synchronize()
        }
    }
}
