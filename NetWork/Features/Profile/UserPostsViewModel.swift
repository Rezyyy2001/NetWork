//
//  UserPostsViewModel.swift
//  NetWork
//
//  Created by Rezka Yuspi on 6/3/26.
//

import Foundation

@MainActor
final class UserPostsViewModel: ObservableObject, HitRequestTracking {
    private let service: any PostServicing
    let hitRequestService: any HitRequestServicing

    @Published var hits: [HitPost] = []
    @Published var active: Bool = true
    @Published var requestedPostIDs: Set<String> = []
    @Published var acceptedPostIDs: Set<String> = []
    @Published var errorMessage: String?

    private let userID: String
    private(set) var fetchTask: Task<Void, Never>?

    init(userID: String,
         service: any PostServicing = PostService(),
         hitRequestService: any HitRequestServicing = HitRequestService(),
         autoFetch: Bool = true) {
        self.userID = userID
        self.service = service
        self.hitRequestService = hitRequestService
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
