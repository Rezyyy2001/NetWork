//
//  UserPostsViewModel.swift
//  NetWork
//
//  Created by Rezka Yuspi on 6/3/26.
//

import Foundation

@MainActor
final class UserPostsViewModel: ObservableObject, HitRequestTracking {
    private let service = PostService()
    let hitRequestService = HitRequestService()

    @Published var hits: [HitPost] = []
    @Published var active: Bool = true
    @Published var requestedPostIDs: Set<String> = []
    @Published var acceptedPostIDs: Set<String> = []
    @Published var errorMessage: String?

    private let userID: String
    
    init(userID: String, autoFetch: Bool = true) {
        self.userID = userID
        if autoFetch {
            Task { try? await fetchUserPosts() }
        }
    }
    
    func fetchUserPosts() async throws {
        self.hits = try await service.fetchUserPosts(userID: userID, active: active)
    }
}
