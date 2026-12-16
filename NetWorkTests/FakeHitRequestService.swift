//
//  FakeHitRequestService.swift
//  NetWork
//
//  Created by Rezka Yuspi on 12/15/26.
//

@testable import NetWork
import Foundation

struct FakeHitRequestService: HitRequestServicing {
    var errorToThrow: Error? = nil
    var existingRequestIDs: [String] = []
    var acceptedRequestsIDs: [String] = []
    
    func sendRequest(postID: String, posterID: String) async throws {
        if let errorToThrow {
            throw errorToThrow
        }
    }
    
    func cancelRequest(postID: String) async throws {
        if let errorToThrow {
            throw errorToThrow
        }
    }
    
    func fetchExistingRequests() async -> [String] {
        return existingRequestIDs
    }
    
    func fetchAcceptedRequests() async -> [String] {
        return acceptedRequestsIDs
    }
}
