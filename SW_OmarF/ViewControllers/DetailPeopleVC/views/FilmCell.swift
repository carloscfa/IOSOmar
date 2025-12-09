//
//  FilmCell.swift
//  SW_OmarF
//
//  Created by silenGSR on 2/12/25.
//

import SwiftUI

struct FilmCell: View {
    
    var film: Film
    
    var body: some View {
        
        VStack {
            
            if let date = film.date {
                
                Text(DateFormatter.dateLong.string(from: date))
                    .font(.footnote)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(Constants.smallPadding)
            }
            
            Text(film.title)
                .font(.title)
            
            if let episodeID = film.episodeID {
                
                Text("fcellEpisode".localized(param: episodeID))
                    .font(.footnote)
                
            }
            
            Text("fcellDirectedBy".localized(param: film.director))
                .font(.subheadline)
                .padding(Constants.smallPadding)
            
            LineDividerView()
        }
    }
}

#Preview {
    let film = Film(id: "1", title: "Titulo", date: Date(), director: "director", episode: "episode1", urlString: "")
    FilmCell(film: film)
}
