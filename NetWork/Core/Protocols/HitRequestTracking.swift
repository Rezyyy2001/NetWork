//
//  HitRequestTracking.swift
//  NetWork
//
//  Created by Rezka Yuspi on 12/2/26.
//

import Foundation

@MainActor
protocol HitRequestTracking: AnyObject {
    var requestedPostIDs: Set<String> { get set }
    var acceptedPostIDs: Set<String> { get set }
    var errorMessage: String? { get set }
    var hitRequestService: any HitRequestServicing { get }
}

extension HitRequestTracking {
    func sendRequest(for post: HitPost) {
        Task {
            do {
                try await hitRequestService.sendRequest(postID: post.id, posterID: post.userID)
                requestedPostIDs.insert(post.id)
            } catch {
                errorMessage = "Couldn't send request"
            }
        }
    }

    func cancelRequest(for post: HitPost) {
        Task {
            do {
                try await hitRequestService.cancelRequest(postID: post.id)
                requestedPostIDs.remove(post.id)
            } catch {
                errorMessage = "Couldn't cancel request"
            }
        }
    }

    func fetchExistingRequests() {
        Task {
            let postIDs = await hitRequestService.fetchExistingRequests()
            requestedPostIDs = Set(postIDs)
        }
    }

    func fetchAcceptedRequests() {
        Task {
            let postIDs = await hitRequestService.fetchAcceptedRequests()
            acceptedPostIDs = Set(postIDs)
        }
    }

    func isRequestingLate(for post: HitPost) -> Bool {
        post.date.isWithin(HitRequestService.lateWarningWindow) && !post.date.hasPassed
    }

    func hitHasPassed(for post: HitPost) -> Bool {
        post.date.hasPassed
    }

    func minutesUntilHit(for post: HitPost) -> Int {
        post.date.minutesFromNow
    }
}
