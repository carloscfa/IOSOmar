//
//  Dictionary+ext.swift
//  SW_OmarF
//
//  Created by silenGSR on 1/12/25.
//

import Foundation

extension Dictionary {
    
    func string(_ key: String) -> String? {
        
        if let dict = self as? [String: Any] {
            
            if let value = dict[key] as? String {
                return value
            }
            else if let value = dict[key] as? NSNumber {
                return value.stringValue
            }
        }
        return nil
    }
}

extension Dictionary where Key == String {
    func array<T>(forKey key: String) -> [T]? {
        return self[key] as? [T]
    }
}
