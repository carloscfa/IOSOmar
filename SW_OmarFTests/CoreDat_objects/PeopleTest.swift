//
//  ObjectSwiftDataTest.swift
//  SW_OmarF
//
//  Created by silenGSR on 8/12/25.
//

import XCTest
@testable import SW_OmarF

final class PeopleTests: XCTestCase {
    
    func testConvenienceInitFromJSON_succeedsWithValidJSON() {
        let json: [String: Any] = [
            "url": "https://swapi.dev/api/people/36/",
            "name": "Jar Jar Binks",
            "gender": "male",
            "birth_year": "52BBY",
            "films": [
                "https://swapi.dev/api/films/1/",
                "https://swapi.dev/api/films/2/"
            ]
        ]
        
        let people = People(json: json)
        
        XCTAssertNotNil(people)
        XCTAssertEqual(people?.id, "36")
        XCTAssertEqual(people?.urlString, "https://swapi.dev/api/people/36/")
        XCTAssertEqual(people?.name, "Jar Jar Binks")
        XCTAssertEqual(people?.filmsURL.count, 2)
        XCTAssertEqual(people?.sortIdentifier, 36)
    }
    
    func testConvenienceInitFromJSON_failsWithoutURL() {
        let json: [String: Any] = [
            "name": "Someone",
            "gender": "n/a"
        ]
        
        let people = People(json: json)
        XCTAssertNil(people, "Object can not be create without ID")
    }
    
    func testConvenienceInitFromJSON_failsWithoutWrongURL() {
        
        let json: [String: Any] = [
            "name": "Someone",
            "gender": "n/a",
            "url": "https://swapi.dev/api/people/luke/"
        ]
        
        let people = People(json: json)
        XCTAssertNil(people, "Object can be create without ID, we asume url contains the INT value of ID")
    }
    
    func testDisplayImageName_male() {
        let people = People(
            id: "1",
            url: "https://swapi.dev/api/people/1/",
            name: "Luke Skywalker",
            gender: "MaLe",
            birthYear: nil,
            films: []
        )
        
        XCTAssertEqual(people.displayImageName, "image_gender_male")
    }
    
    func testDisplayImageName_female() {
        let people = People(
            id: "2",
            url: "https://swapi.dev/api/people/2/",
            name: "Leia Organa",
            gender: "femAle",
            birthYear: nil,
            films: []
        )
        
        XCTAssertEqual(people.displayImageName, "image_gender_female")
    }
    
    func testDisplayImageName_unknown() {
        let people = People(
            id: "3",
            url: "https://swapi.dev/api/people/3/",
            name: "R2-D2",
            gender: "n/a",
            birthYear: nil,
            films: []
        )
        
        XCTAssertEqual(people.displayImageName, "image_gender_unknown")
    }
    
    func testMockPeople_returnsExpectedValues() {
        let mock = People.mockPeople()
        
        XCTAssertEqual(mock.id, "36")
        XCTAssertEqual(mock.name, "Jar Jar Binks")
        XCTAssertEqual(mock.urlString, "https://swapi.dev/api/people/36/")
        XCTAssertEqual(mock.filmsURL.count, 2)
    }
}
