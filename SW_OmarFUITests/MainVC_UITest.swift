//
//  MainVC_UITest.swift
//  SW_OmarF
//
//  Created by silenGSR on 7/12/25.
//

import XCTest

final class MainVC_UITest: XCTestCase {
    
    func test_app_full() {
        
        let app = XCUIApplication()
        app.launch()
        
        full_flow(app)
    }
    
    func test_open_search() {
        
        let app = XCUIApplication()
        app.launch()
        
        let scrollData = app.otherElements[AccessibilityKey.mainListPeopleView.rawValue]
        
        if scrollData.waitForExistence(timeout: 3) {
            openSearchAndClose(app)
        }
        else {
            full_flow(app)
        }
    }
    
    func full_flow(_ app: XCUIApplication) {
        
        print("⚠️ FULL FLOW")
        
        let mainRoot = app.otherElements[AccessibilityKey.rootMainVC.rawValue]
        XCTAssertTrue(mainRoot.waitForExistence(timeout: 2))
        
        checkDownloadingFirstItems_if_needed(app)
        
        if checkNotInternet_if_needed(app) == false {
            
            // not (internet visible), so we will check the open Search
            
            openSearchAndClose(app)
        }
    }
    
    /// open search and close
    func openSearchAndClose(_ app: XCUIApplication) {
        
        print("⚠️ open search")
        
        let searchButton = app.buttons[AccessibilityKey.mainButtonSearch.rawValue]
        XCTAssertTrue(searchButton.waitForExistence(timeout: 2))
        searchButton.tap()
        
        let searchRoot = app.otherElements[AccessibilityKey.rootSearchVC.rawValue]
        
        XCTAssertTrue(searchRoot.waitForExistence(timeout: 2),
                      "earchVC should be was at screen")
        
        let closeSearchButton = app.otherElements[AccessibilityKey.searchDismissButton.rawValue]
        
        XCTAssertTrue(closeSearchButton.waitForExistence(timeout: 3),
                      "Dismiss earchVC not exist")
        
        closeSearchButton.tap()
        
        XCTAssertFalse(closeSearchButton.waitForExistence(timeout: 5),
                       "SearchVC still on screen")
    }
    
    /// check if view not internet is visible
    /// Return TRUE: for is in screen
    /// Note: This view will tap automatcally to download
    func checkNotInternet_if_needed(_ app: XCUIApplication) -> Bool {
        
        print("⚠️ CHECK NOT INTERNET")
        
        let needInternetView = app.descendants(matching: .any)[AccessibilityKey.mainNotInternetView.rawValue]
        
        if needInternetView.waitForExistence(timeout: 2) {
            
            let buttonRefreshData = app.descendants(matching: .any)[AccessibilityKey.mainButtonTryAgain.rawValue]
            
            XCTAssertTrue(buttonRefreshData.waitForExistence(timeout: 15),
                          "button refresh data need to exist")
            
            // tap to download after 15 seconds and check the flow again
            buttonRefreshData.tap()
            
            full_flow(app)
            
            return true
        }
        
        // not internet view visible
        return false
    }
    
    /// check if is first install and need to download items
    func checkDownloadingFirstItems_if_needed(_ app: XCUIApplication) {
        
        print("⚠️ DOWNLOADING")
        
        let loadingView = app.otherElements[AccessibilityKey.mainButtonTryAgain.rawValue]
        
        if loadingView.waitForExistence(timeout: 3) {
            let notExistsPredicate = NSPredicate(format: "exists == false")
            let expectation = XCTNSPredicateExpectation(
                predicate: notExistsPredicate,
                object: loadingView
            )
            let result = XCTWaiter.wait(for: [expectation], timeout: 10)
            
            XCTAssertNotEqual(result, .timedOut,
                              "Too much time (10 seconds) try to loading files {something was wrong} ")
            
            full_flow(app)
        }
    }
}
