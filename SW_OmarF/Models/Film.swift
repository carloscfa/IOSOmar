//
//  Fims.swift
//  SW_OmarF
//
//  Created by silenGSR on 2/12/25.
//

import Foundation
import SwiftData

@Model
final class Film {
    
    @Attribute(.unique) var id: String
    
    var title: String
    var date: Date?
    var director: String
    var urlString: String
    var episodeID: String?
    
    init(id: String,
         title: String,
         date: Date?,
         director: String,
         episode: String,
         urlString: String) {
        
        self.id = id
        self.title = title
        self.date = date
        self.director = director
        self.episodeID = episode
        self.urlString = urlString
    }
    
    convenience init?(json: [String: Any]?) {
        
        guard let json = json,
              let id = json.string("url")?.extractURLId
        else {
            return nil
        }
        
        self.init(id: id,
                  title: json.string("title") ?? "-",
                  date: Date.getFromPublishString(json.string("release_date")),
                  director: json.string("director") ?? "-",
                  episode: json.string("episode_id") ?? "",
                  urlString: json.string("url") ?? "")
    }
}
