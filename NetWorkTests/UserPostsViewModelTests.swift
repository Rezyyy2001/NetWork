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
        let fake = FakePostService(activePosts: [
            makePost(id: "post-1"),
            makePost(id: "post-2")
        ])

        // When: the view model is created (it fetches automatically) and the fetch finishes
        let viewModel = UserPostsViewModel(userID: "test-user", service: fake)
        await viewModel.fetchTask?.value

        // Then: hits contains exactly those posts
        #expect(viewModel.hits.map(\.id) == ["post-1", "post-2"])
    }

    @Test func staleFetchDoesNotOverwriteNewerResult() async {
        // Given: Past is slow, Active is fast
        let fake = FakePostService(
            activePosts: [makePost(id: "active-1")],
            pastPosts: [makePost(id: "past-1")],
            pastDelay: .milliseconds(200)
        )
        let viewModel = UserPostsViewModel(userID: "test-user", service: fake, autoFetch: false)

        // When: the user taps Past, then quickly taps Active
        viewModel.active = false
        viewModel.fetchUserPosts()
        let pastTask = viewModel.fetchTask

        viewModel.active = true
        viewModel.fetchUserPosts()

        // Wait for both: Active finishes first, the stale Past fetch finishes last
        await viewModel.fetchTask?.value
        await pastTask?.value

        // Then: hits shows Active (the last tap), not the stale Past result
        #expect(viewModel.hits.map(\.id) == ["active-1"])
    }
    
    @Test func errorMessageIsNotNillWhenTriggered() async {
        let fake = FakePostService(
            errorToThrow: URLError(.notConnectedToInternet)
        )
        let viewModel = UserPostsViewModel(userID: "test-user", service: fake)
        
        await viewModel.fetchTask?.value
        
        #expect(viewModel.errorMessage != nil)
    }
    
    @Test func pastHitsArePresentInHits() async {
        let fake = FakePostService(
            activePosts: [makePost(id: "active-1")],
            pastPosts: [makePost(id: "past-1")]
        )
        let viewModel = UserPostsViewModel(userID: "test-user", service: fake, autoFetch: false)
        
        viewModel.active = false // Meaning user clicked the past tab
        viewModel.fetchUserPosts()
        
        await viewModel.fetchTask?.value

        #expect(viewModel.hits.map(\.id) == ["past-1"])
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
