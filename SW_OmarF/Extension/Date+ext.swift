//
//  Date+ext.swift
//  SW_OmarF
//
//  Created by silenGSR on 2/12/25.
//

import UIKit

extension DateFormatter {
    
    static let publishFilm: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
    
    static let dateLong: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .long
        f.timeStyle = .none
        return f
    }()
}

extension Date {
    
    static func getFromPublishString(_ string: String?) -> Date? {
        guard let dateString = string else { return nil }
        return DateFormatter.publishFilm.date(from: dateString)
    }
}
