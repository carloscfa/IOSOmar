//
//  DetailPeopleVC.swift
//  SW_OmarF
//
//  Created by silenGSR on 1/12/25.
//

import SwiftUI
import SwiftData

struct DetailPeopleVC: View {
    
    var person: People
    
    @Query private var films: [Film]
    
    @State private var showNotInternet: Bool = false
    
    init(person: People) {
        self.person = person
        
        let filmIDs = person.filmsURL
        
        _films = Query(
            filter: #Predicate<Film> { film in
                filmIDs.contains(film.urlString)
            },
            sort: \Film.date
        )
    }
    
    var needToDownload: [String] {
        
        let downloaded = films.compactMap({$0.urlString})
        let personFilmsURL = person.filmsURL
        
        let needToDownload = personFilmsURL.filter({ !downloaded.contains($0)})
        
        return needToDownload
    }
    
    var body: some View {
        
        PeopleCell(isHeader: true,
                   person: person)
        .padding(.top, Constants.defaultPadding)
        .padding(.leading, Constants.defaultPadding)
        .padding(.trailing, Constants.defaultPadding)
        .onAppear(perform: downloadFilms)
        
        ScrollView {
            
            if needToDownload.count > 0 {
                
                BannerDownloadFilmsView(onButtonTap: {
                    downloadFilms()
                }, totalItems: needToDownload.count)
                .padding(.top, Constants.smallPadding)
                .padding(.trailing, Constants.defaultPadding)
                .padding(.bottom, Constants.smallPadding)
            }
            
            ForEach(films) { item in
                
                FilmCell(film: item)
                    .padding(.trailing, Constants.defaultPadding)
            }
        }
        .padding(.top, Constants.defaultPadding)
        .padding(.leading, Constants.defaultPadding)
        .padding(.trailing, 0)
        .onAppear(perform: downloadFilms)
        .noInternetAlert(isPresented: $showNotInternet)
    }
    
    private func downloadFilms() {
        
        if needToDownload.isEmpty { return }
        
        if !APIManager.hasInternetConnection() {
            
            showNotInternet = true
        } else {
            Task {
                await APIHelper.fetchFilmsGroup(from: needToDownload) { film in
                    try? await FilmRepository.saveFilm(film)
                }
            }
        }
    }
}

#Preview {
    DetailPeopleVC(person: People.mockPeople())
}
