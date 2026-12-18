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
        let fake = FakeHitRequestService()
        let tracker = TestTracker(service: fake)
        let post = makePost(id: "123")
        // When and wait
        await tracker.sendRequest(for: post).value
        // Then
        #expect(tracker.requestedPostIDs == ["123"])
    }
    
    @Test func cancelRequestRemovesPostID() async {
        // Given
        let fake = FakeHitRequestService()
        let tracker = TestTracker(service: fake)
        let post = makePost(id: "123")
        // When
        await tracker.sendRequest(for: post).value
        // Wait
        await tracker.cancelRequest(for: post).value
        // Then
        #expect(tracker.requestedPostIDs.isEmpty)
    }
    
    @Test func fetchExistingRequestsSetsRequestedPostIDs() async {
        // Given
        let fake = FakeHitRequestService(existingRequestIDs: ["post-1", "post-2"])
        let tracker = TestTracker(service: fake)
        // When
        await tracker.fetchExistingRequests().value
        // Then
        #expect(tracker.requestedPostIDs == ["post-1", "post-2"])
    }
    
    @Test func fetchAcceptedRequestsSetsAcceptedPostIDs() async {
        let fake = FakeHitRequestService(acceptedRequestsIDs: ["post-1", "post-2"])
        let tracker = TestTracker(service: fake)
        await tracker.fetchAcceptedRequests().value
        #expect(tracker.acceptedPostIDs == ["post-1", "post-2"])
    }
    
    @Test func sendRequestFailureSetsError() async {
        // given
        let fake = FakeHitRequestService(
            errorToThrow: URLError(.badServerResponse)
        )
        let tracker = TestTracker(service: fake)
        let post = makePost(id: "123")
        // when
        await tracker.sendRequest(for: post).value
        // then
        #expect(tracker.errorMessage != nil)
        #expect(tracker.requestedPostIDs.isEmpty)
    }
    
    @Test func cancelRequestFailureKeepsPostID() async {
        // given
        let fake = FakeHitRequestService(
            errorToThrow: URLError(.badServerResponse)
        )
        let tracker = TestTracker(service: fake)
        tracker.requestedPostIDs = ["123"]
        let post = makePost(id: "123")
        
        // when
        await tracker.cancelRequest(for: post).value
        // then
        #expect(tracker.errorMessage != nil)
        #expect(tracker.requestedPostIDs == ["123"])
    }
    
    @Test func lateRequestWarningDisplays() {
        // Given
        let fake = FakeHitRequestService()
        let tracker = TestTracker(service: fake)
        let post = makePost(id: "123", date: Date().addingTimeInterval(1800))
        // When
        let isLate = tracker.isRequestingLate(for: post)
        // Then
        #expect(isLate)
    }
    
    @Test func requestFarAheadIsNotLate() {
        let fake = FakeHitRequestService()
        let tracker = TestTracker(service: fake)
        let post = makePost(id: "123", date: Date().addingTimeInterval(7200))
        let isLate = tracker.isRequestingLate(for: post)
        #expect(!isLate)
    }
    
    @Test func requestForPastHitIsNotLate() {
        let fake = FakeHitRequestService()
        let tracker = TestTracker(service: fake)
        let post = makePost(id: "123", date: Date().addingTimeInterval(-3600))
        let isLate = tracker.isRequestingLate(for: post)
        #expect(!isLate)
    }
    
    // MARK: - Helpers
    
    private func makePost(id: String, date: Date = Date()) -> HitPost {
        HitPost(
            id: id,
            userID: "test-user",
            posterName: "Test Player",
            posterUTR: nil,
            posterUSTA: nil,
            location: "Test Court",
            city: "Test City",
            date: date,
            extraInfo: "",
            numberOfPeople: 2,
            isPublic: true,
            profilePictureURL: nil,
            latitude: nil,
            longitude: nil
        )
    }
}


