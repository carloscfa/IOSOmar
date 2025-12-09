//
//  FilmTests.swift
//  SW_OmarF
//
//  Created by silenGSR on 8/12/25.
//

import XCTest
@testable import SW_OmarF

final class FilmTests: XCTestCase {
    
    func testConvenienceInitFromJSON_succeedsWithValidJSON() {
         let json: [String: Any] = [
             "url": "https://swapi.dev/api/films/1/",
             "title": "A New Hope",
             "release_date": "1977-05-25",
             "director": "George Lucas",
             "episode_id": "4"
         ]
         
         let film = Film(json: json)
         
         XCTAssertNotNil(film)
         XCTAssertEqual(film?.id, "1")
         XCTAssertEqual(film?.title, "A New Hope")
         XCTAssertEqual(film?.director, "George Lucas")
         XCTAssertEqual(film?.episodeID, "4")
         XCTAssertEqual(film?.urlString, "https://swapi.dev/api/films/1/")
         XCTAssertNotNil(film?.date)
     }
     
     func testConvenienceInitFromJSON_failsWithoutURL() {
         let json: [String: Any] = [
             "title": "A New Hope",
             "director": "George Lucas",
         ]
         
         let film = Film(json: json)
         
         XCTAssertNil(film, "Object can not be create without ID")
     }
    
    func testConvenienceInitFromJSON_failsWithoutWrongURL() {
        let json: [String: Any] = [
            "title": "A New Hope",
            "director": "George Lucas",
            "url": "https://swapi.dev/api/films/newHope/",
        ]
        
        let film = Film(json: json)
        
        XCTAssertNil(film, "Object can be create without ID, we asume url contains the INT value of ID")
    }
 }
