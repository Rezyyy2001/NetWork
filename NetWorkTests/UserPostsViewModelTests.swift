//
//  UserPostsViewModelTests.swift
//  NetWork
//
//  Created by Rezka Yuspi on 12/11/26.
//

import Testing
import Foundation
@testable import NetWork

@MainActor
struct UserPostsViewModelTests {

    @Test func fetchPutsServicePostsInHits() async {
        // Given: the service will return two posts
        let fake = FakePostService(postsToReturn: [
            makePost(id: "post-1"),
            makePost(id: "post-2")
        ])

        // When: the view model is created (it fetches automatically) and the fetch finishes
        let viewModel = UserPostsViewModel(userID: "test-user", service: fake)
        await viewModel.fetchTask?.value

        // Then: hits contains exactly those posts
        #expect(viewModel.hits.map(\.id) == ["post-1", "post-2"])
    }

    // MARK: - Helpers

    private func makePost(id: String) -> HitPost {
        HitPost(
            id: id,
            userID: "test-user",
            posterName: "Test Player",
            posterUTR: nil,
            posterUSTA: nil,
            location: "Test Court",
            city: "Test City",
            date: Date(),
            extraInfo: "",
            numberOfPeople: 2,
            isPublic: true,
            profilePictureURL: nil,
            latitude: nil,
            longitude: nil
        )
    }
}
