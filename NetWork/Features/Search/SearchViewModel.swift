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
    private var searchTask: Task<Void, Never>?

    // searches users in firestore database
    func searchUsers() {
        searchTask?.cancel()

        guard !searchText.trimmingCharacters(in: .whitespaces).isEmpty else {
            searchResults = []
            return
        }

        searchTask = Task {
            try? await Task.sleep(nanoseconds: 200_000_000)
            guard !Task.isCancelled else { return }

            do {
                let results = try await service.searchUsers(matching: searchText)
                guard !Task.isCancelled else { return }
                self.searchResults = results
            } catch {
                guard !Task.isCancelled else { return }
                self.errorMessage = "Could not search for players"
                self.showErrorAlert = true
            }
        }
    }
}
