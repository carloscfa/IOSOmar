//
//  APIManager.swift
//  SW_OmarF
//
//  Created by silenGSR on 1/12/25.
//

import Alamofire
import Foundation
import SwiftData

typealias APIResultJson = ((_ json: [String: Any]?, _ error: Error?)->Void)?
typealias APIResultPage = ((_ nextPage: String?, _ error: Error?)->Void)?
typealias APIResultFilms = ((_ error: Error?)->Void)?
typealias APIResultNoResults = ((_ noResults: Bool)->Void)?

extension Error {
    
    var customErrorDescription: String? {
        let genericError: String = "gErrorDescription".localized
        
        if let customError = self as? ApiError {
            return customError.errorDescription ?? genericError
        }
        
        return self.localizedDescription
        
    }
}

struct ApiError: Error, LocalizedError {
    let code: Int
    let userInfo: [String: Any]
    
    init(code: Int, userInfo: [String : Any]) {
        self.code = code
        self.userInfo = userInfo
    }
    
    var errorDescription: String? {
        if let description = userInfo[NSLocalizedDescriptionKey] as? String {
            return description.localized
        }
        return self.localizedDescription
    }
    
    init(_ apiError: APIErrorCode) {
        self.init(code: apiError.rawValue,
                  userInfo: [NSLocalizedDescriptionKey: apiError.localizedDescription])
    }
}

enum APIErrorCode: Int {
    
    case invalidFormat = -1
    case emptyResponse = 1
    case notInternet = 99
    
    var localizedDescription: String {
        switch self {
        case .invalidFormat:
            return "apiError_invalidFormat".localized
        case .emptyResponse:
            return "apiError_emptyResponse".localized
        case .notInternet:
            return "apiError_not_intenet".localized
        }
    }
}

struct APIManager {
    
    private init() {}
    
    static func hasInternetConnection() -> Bool {
        return NetworkReachabilityManager()?.isReachable ?? false
    }
    
    /// Converting the old version Calls to new methods, this available for more than iOS 15
    static func getJsonAsync(urlString: String) async throws -> [String: Any] {
        
        try await withCheckedThrowingContinuation { continuation in
            
            getJson(urlString: urlString) { json, error in
                
                if let error = error {
                    continuation.resume(throwing: error)
                } else if let json = json {
                    continuation.resume(returning: json)
                } else {
                    continuation.resume(
                        throwing: ApiError(.emptyResponse)
                    )
                }
            }
        }
    }
    
    /// Example for old iOS version, using Blocks and Completion for async API Calls
    static func getJson(urlString: String,
                        completion: APIResultJson) {
        
        AF.request(urlString)
            .validate()
            .responseData { response in
                switch response.result {
                case .success(let data):
                    do {
                        let json = try JSONSerialization.jsonObject(with: data, options: [])
                        
                        if let dict = json as? [String: Any] {
                            completion?(dict, nil)
                        }
                        else if let dict = json as? [[String:Any]] {
                            completion?(["result":dict], nil)
                        }
                        else{
                            completion?(nil, ApiError(.invalidFormat))
                        }
                        
                    } catch {
                        print("JSON error:", error)
                        completion?(nil, ApiError(.invalidFormat))
                    }
                    
                case .failure(let error):
                    print("Request error:", error)
                    completion?(nil, error)
                }
            }
    } 
}
