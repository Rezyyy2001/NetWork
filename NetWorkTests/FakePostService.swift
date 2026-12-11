//
//  FakePostService.swift
//  NetWork
//
//  Created by Rezka Yuspi on 12/11/26.
//

@testable import NetWork
import Foundation

struct FakePostService: PostServicing {
    var postsToReturn: [HitPost] = []
    
    func fetchUserPosts(userID: String, active: Bool) async throws -> [HitPost] {
        return postsToReturn
    }
}
