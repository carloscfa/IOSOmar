//
//  People.swift
//  SW_OmarF
//
//  Created by silenGSR on 1/12/25.
//

import Foundation
import UIKit
import SwiftData


@Model
final class People {
    
    @Attribute(.unique) var id: String
    
    var sortIdentifier: Int
    
    var urlString: String
    
    var name: String
    
    private var gender: String
    var displayImageName: String {
        let genderEnum: GenderImageName = .init(rawValue: gender.lowercased()) ?? .unknown
        return genderEnum.imageNamed
    }
    
    private var birthYear: String?
    private var yearObject: SWYear {
        return SWYear(from: birthYear)
    }
    var displayBirthdate: String {
        return yearObject.display
    }
    var age: Double {
        return yearObject.age
    }
    
    var filmsURL: [String] = []
    
    
    init(id: String,
         url: String,
         name: String,
         gender: String,
         birthYear: String? = nil,
         films: [String]) {
        
        self.id = id
        self.name = name
        self.gender = gender
        self.birthYear = birthYear
        self.sortIdentifier = Int(id) ?? 0
        self.filmsURL = films
        self.urlString = url
    }
    
    convenience init?(json: [String: Any]?) {
        
        guard let json = json, let id = json.string("url")?.extractURLId else {
            return nil
        }
        
        let films: [String] = json.array(forKey: "films") ?? []
        
        self.init(id: id,
                  url: json.string("url") ?? "",
                  name: json.string("name") ?? "-",
                  gender: json.string("gender") ?? "",
                  birthYear:json.string("birth_year"),
                  films: films)
        
    }
    
    static func mockPeople() -> People {
        return People
            .init(id: "36",
                  url: "https://swapi.dev/api/people/36/",
                  name: "Jar Jar Binks",
                  gender: "male",
                  birthYear: "52BBY",
                  films: ["https://swapi.dev/api/films/1/",
                          "https://swapi.dev/api/films/2/"])
    }
}


enum GenderImageName: String {
    case unknown = "unknown"
    case female = "female"
    case male = "male"
    
    var imageNamed: String {
        
        return "image_gender_\(self.rawValue)"
    }
}

struct SWYear {
    
    enum TypeYear: String {
        case unknown = "Unknown Era"
        case bby = "BBY"
        case aby = "ABY"
        case bfe = "BFE"
        case afe = "AFE"
        
        var displayEra: String {
            switch self {
            case .unknown: return "swAges_unknow".localized
            case .bby: return "swAges_bby".localized
            case .aby: return "swAges_aby".localized
            case .bfe:  return "swAges_bfe".localized
            case .afe:  return "swAges_afe".localized
            }
        }
    }
    
    private var fullString: String
    private var yearNumber: Double?
    private var type: TypeYear
    
    var display: String {
        
        var result: String = ""
        if let year = yearNumber {
            result = "\(year) ".replacingOccurrences(of: ".0 ", with: " ")
        }
        return result + type.displayEra
    }
    
    var age: Double {
        let offset: Double = yearNumber ?? 0
        switch self.type {
        case .unknown:
            return offset + 80000
            
        case .bby:
            return offset + 500
            
        case .aby:
            return offset + 1000
            
        case .bfe:
            return offset + 2000
            
        case .afe:
            return offset + 5000
        }
    }
    
    private init(fullString: String,
                 numberYear: Double?,
                 typeYear: TypeYear) {
        
        self.fullString = fullString
        self.yearNumber = numberYear
        self.type = typeYear
    }
    
    init(from string: String?) {
        
        guard let string = string, !string.isEmpty else {
            self.init(fullString: "",
                      numberYear: nil,
                      typeYear: .unknown)
            return
        }
        
        let lettersNumber: String = string.filter { $0.isLetter }
        
        let yearNumber: Double? = {
            let newString = string.replacingOccurrences(of: lettersNumber, with: "")
            return Double(newString)
        }()
        
        self.init(fullString: string,
                  numberYear: yearNumber,
                  typeYear: TypeYear(rawValue: lettersNumber) ?? .unknown)
    }
}
