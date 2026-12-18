//
//  HitsViewModel.swift
//  NetWork
//
//  Created by Rezka Yuspi on 6/1/26.
//

import FirebaseFirestore

@MainActor
final class HitsViewModel: ObservableObject, HitRequestTracking {
    private let postService = PostService()
    private let friendService = FriendService()
    let hitRequestService: any HitRequestServicing
    
    @Published var hits: [HitPost] = []
    
    @Published var isNewest: Bool = true
    @Published var numberOfPeople: Int = 0
    @Published var isFriends: Bool = false
    
    @Published var showFilter: Bool = false
    
    @Published var utrRange: [CGFloat] = [1, 16]
    @Published var ustaRange: [CGFloat] = [1, 7]
    
    @Published var requestedPostIDs: Set<String> = []
    
    @Published var acceptedPostIDs: Set<String> = []

    @Published var errorMessage: String?
    
    init(hitRequestService: any HitRequestServicing = HitRequestService()) {
        self.hitRequestService = hitRequestService
    }

    func fetchPosts() {
        Task { await fetchPostsAsync() }
    }

    func fetchPostsAsync() async {
        var friendIDs: [String] = []

        if isFriends == true {
            guard let userID = AuthenticationManager.shared.currentUserID else { return }
            friendIDs = await friendService.fetchFriendIDs(for: userID)
        }

        self.hits = (try? await postService.fetchPosts(
            isNewest: isNewest,
            numberOfPeople: numberOfPeople,
            isFriends: isFriends,
            utrRange: utrRange,
            ustaRange: ustaRange,
            friendIDs: friendIDs
        )) ?? []
    }
}
