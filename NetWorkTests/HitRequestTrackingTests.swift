//
//  HitRequestTrackingTests.swift
//  NetWork
//
//  Created by Rezka Yuspi on 12/16/26.
//

import Testing
import Foundation
@testable import NetWork

final class TestTracker: HitRequestTracking {
    var requestedPostIDs: Set<String> = []
    var acceptedPostIDs: Set<String> = []
    var errorMessage: String?
    let hitRequestService: any HitRequestServicing
    
    init(service: any HitRequestServicing) {
        self.hitRequestService = service
    }
}

@MainActor
struct HitRequestTrackingTests {
    
    @Test func sendRequestAddsPostID() async {
        // Given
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


