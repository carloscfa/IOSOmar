//
//  AppData.swift
//  SW_OmarF
//
//  Created by silenGSR on 6/12/25.
//

import Foundation

struct AppData {
    
    @UserDefaultsStorage(key: "nextPagePeopleUrl", defaultValue: nil)
    static var nextPeoplePage : String?
    
    @UserDefaultsStorage(key: "appearance", defaultValue: AppAppearance.system.rawValue)
    static var appearance : String
    
}
