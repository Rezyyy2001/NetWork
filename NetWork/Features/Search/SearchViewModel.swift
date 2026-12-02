//
//  searchViewModel.swift
//  NetWork
//
//  Created by Rezka Yuspi on 3/21/25.
//

import SwiftUI
import FirebaseFirestore

@MainActor
final class SearchViewModel: ObservableObject {
    
    @Published var searchText: String = "" // The string that is entered in the search bar
    @Published var searchResults: [UserStub] = [] // spits back an array of userStubs matching the searchText string
    @Published var errorMessage: String = ""
    @Published var showErrorAlert: Bool = false

    private let service = SearchService()

    // searches users in firestore database
    func searchUsers() {
        guard !searchText.trimmingCharacters(in: .whitespaces).isEmpty else {
            searchResults = []
            return
        }
        Task {
            do {
                self.searchResults = try await service.searchUsers(matching: searchText)
            } catch {
                self.errorMessage = "Could not search for players"
                self.showErrorAlert = true
            }
        }
    }
}
