//
//  ConfirmedHitsViewModel.swift
//  NetWork
//
//  Created by Rezka Yuspi on 7/4/26.
//

import FirebaseFirestore

@MainActor
final class ConfirmedHitsViewModel: ObservableObject {
    private let service = HitRequestService()
    @Published var acceptedHitPosts: [ConfirmedHit] = []
    @Published var showUpcoming: Bool = true

    func fetchConfirmedHits() {
        guard let uid = AuthenticationManager.shared.currentUserID else { return }
        Task {
            self.acceptedHitPosts = (try? await service.confirmedHits(
                for: uid,
                upcoming: showUpcoming
            )) ?? []
        }
    }
}
