//
//  PeopleCell.swift
//  SW_OmarF
//
//  Created by silenGSR on 1/12/25.
//

import SwiftUI

struct PeopleCell: View {
    
    var isHeader: Bool = false
    var person: People
    
    var body: some View {
        
        HStack {
            VStack {
                
                Image(person.displayImageName)
                    .resizable()
                    .scaledToFill()
                    .frame(width: Constants.imageHeight,
                           height: Constants.imageHeight)
                 
                Text("Id.: \(person.id)")
                    .font(.caption)
                    .padding(.top, Constants.smallPadding)
                
            }
            .padding(.leading, isHeader ? Constants.smallPadding : 0)
            
            
            VStack(alignment: isHeader ? .center : .leading)  {
                
                Text(person.name)
                    .font(.title)
                    .multilineTextAlignment(isHeader ? .center : .leading)
                    .padding(.top, Constants.smallPadding)
                
                Text(person.displayBirthdate)
                    .font(.subheadline)
                    .multilineTextAlignment(isHeader ? .center : .leading)
                
                let totalFims: String = {
                    if person.filmsURL.count == 0 {
                        return "pcell_no_films"
                    }
                    
                    return "pcell_n_films".localized(param: person.filmsURL.count)
                }()
                
                Text(totalFims)
                    .font(.footnote)
                    .padding(.top, Constants.smallPadding)
                    .padding(.bottom, Constants.smallPadding)
            }
            .padding(.trailing, isHeader ? Constants.defaultPadding : 0)
            .padding(.leading, isHeader ? Constants.smallPadding : Constants.defaultPadding)
            
            if !isHeader {
                
                Spacer()
                
                VStack {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 16))
                        .foregroundColor(.gray)
                }
            }
        }
        .background(
            
            RoundedRectangle(cornerRadius: isHeader ? Constants.cornerRadius : 0, style: .continuous)
                .fill(isHeader ? Color(.systemGray5) : Color(.clear))
                .stroke(Color.gray,
                        lineWidth: isHeader ? Constants.strokeWidth : 0)
        )
    }
}

#Preview {
    PeopleCell(person: People.mockPeople())
}
