//
//  FakePostService.swift
//  NetWork
//
//  Created by Rezka Yuspi on 12/11/26.
//

@testable import NetWork
import Foundation

struct FakePostService: PostServicing {
    var activePosts: [HitPost] = []
    var pastPosts: [HitPost] = []
    var pastDelay: Duration = .zero
    var errorToThrow: Error? = nil

    func fetchUserPosts(userID: String, active: Bool) async throws -> [HitPost] {
        if let errorToThrow {
            throw errorToThrow
        }
        if active {
            return activePosts
        }
        // try? so cancellation doesn't stop the sleep early: like Firestore,
        // a cancelled request still finishes and returns its result.
        try? await Task.sleep(for: pastDelay)
        return pastPosts
    }
}
