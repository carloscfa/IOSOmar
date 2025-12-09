//
//  String+ext.swift
//  SW_OmarF
//
//  Created by silenGSR on 1/12/25.
//

import UIKit

extension String {
    
    // MARK: From URL objets API
    
    var extractURLId: String? {
        
        if let url = URL(string: self) {
            let last = url.lastPathComponent
            if last.isValidId {
                return last
            }
        }
        
        return nil
    }
    
    var isValidId: Bool {
        
        if self.isEmpty {
            return false
        }
        
        return self.rangeOfCharacter(from: CharacterSet.decimalDigits.inverted) == nil
    }
    
    // MARK: Localized helper
    
    var localized: String {
        return NSLocalizedString(self, comment: "")
    }
    
    func localized(param: CVarArg) -> String {
        
        String.localizedStringWithFormat(
            NSLocalizedString(self, comment: ""),
            param
        )
    }
}
