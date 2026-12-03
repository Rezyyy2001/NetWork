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
    private var fetchTask: Task<Void, Never>?

    init(userID: String, autoFetch: Bool = true) {
        self.userID = userID
        if autoFetch {
            fetchUserPosts()
        }
    }

    func fetchUserPosts() {
        fetchTask?.cancel()
        let targetActive = active
        fetchTask = Task {
            do {
                let result = try await service.fetchUserPosts(userID: userID, active: targetActive)
                guard !Task.isCancelled else { return }
                hits = result
            } catch {
                guard !Task.isCancelled else { return }
                errorMessage = error.localizedDescription
            }
        }
    }
}
