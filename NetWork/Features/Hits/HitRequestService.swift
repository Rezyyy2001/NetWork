//
//  HitRequestService.swift
//  NetWork
//
//  Created by Rezka Yuspi on 6/14/26.
//

import Foundation
@preconcurrency
import FirebaseFirestore
import FirebaseAuth

protocol HitRequestServicing: Sendable {
    func sendRequest(postID: String, posterID: String) async throws
    func cancelRequest(postID: String) async throws
    func fetchExistingRequests() async -> [String]
    func fetchAcceptedRequests() async -> [String]
}

struct HitRequestService: HitRequestServicing {
    static let lateWarningWindow: TimeInterval = 3600

    private let db = Firestore.firestore()

    private func requestDocumentID(postID: String, requesterID: String) -> String {
        "\(postID)_\(requesterID)"
    }

    func sendRequest(postID: String, posterID: String) async throws {
        guard let requesterID = Auth.auth().currentUser?.uid else { throw AuthError.notSignedIn }
        let docID = requestDocumentID(postID: postID, requesterID: requesterID)

        let hitRequestData: [String: Any] = [
            FirestoreKeys.HitRequestFields.postID: postID,
            FirestoreKeys.HitRequestFields.requesterID: requesterID,
            FirestoreKeys.HitRequestFields.posterID: posterID,
            FirestoreKeys.HitRequestFields.status: HitRequestStatus.pending.rawValue
        ]
        try await db.collection(FirestoreKeys.Collections.hitrequests).document(docID).setData(hitRequestData)
    }

    func cancelRequest(postID: String) async throws {
        guard let requesterID = Auth.auth().currentUser?.uid else { throw AuthError.notSignedIn }
        let docID = requestDocumentID(postID: postID, requesterID: requesterID)
        try await db.collection(FirestoreKeys.Collections.hitrequests).document(docID).delete()
    }

    func acceptRequest(documentID: String) async throws {
        try await db.collection(FirestoreKeys.Collections.hitrequests).document(documentID).updateData([
            FirestoreKeys.HitRequestFields.status: HitRequestStatus.accepted.rawValue
        ])
    }

    func fetchRequests(for postID: String) async throws -> [HitRequestProfile] {
        guard let snapshot = try? await db.collection(FirestoreKeys.Collections.hitrequests)
            .whereField(FirestoreKeys.HitRequestFields.postID, isEqualTo: postID)
            .getDocuments()
        else { return [] }

        let requesterID = snapshot.documents.compactMap { doc -> (userID: String, documentID: String, status: HitRequestStatus)? in
            guard let requesterID = doc.data()[FirestoreKeys.HitRequestFields.requesterID] as? String,
                  let statusRaw = doc.data()[FirestoreKeys.HitRequestFields.status] as? String,
                  let status = HitRequestStatus(rawValue: statusRaw)
            else { return nil }
            return (userID: requesterID, documentID: doc.documentID, status: status)
        }
        return await fetchProfiles(for: requesterID)
    }

    private func fetchProfiles(for requests: [(userID: String, documentID: String, status: HitRequestStatus)]) async -> [HitRequestProfile] {
        var results: [HitRequestProfile] = []
        
        for request in requests {
            guard let doc = try? await db.collection(FirestoreKeys.Collections.users).document(request.userID).getDocument(),
                  let data = doc.data()
            else { continue }
            
            let timestamp = data[FirestoreKeys.UserFields.birthday] as? Timestamp
            
            let userProfile = UserProfile(
                name: data[FirestoreKeys.UserFields.name] as? String ?? "",
                UTR: data[FirestoreKeys.UserFields.utr] as? Double ?? 0.0,
                USTA: data[FirestoreKeys.UserFields.usta] as? Double ?? 0.0,
                usualSpot: data[FirestoreKeys.UserFields.usualSpot] as? String ?? "",
                bio: data[FirestoreKeys.UserFields.bio] as? String ?? "",
                birthday: timestamp?.dateValue(),
                profilePictureURL: data[FirestoreKeys.UserFields.profilePictureURL] as? String
                )
            results.append(HitRequestProfile(documentID: request.documentID, userProfile: userProfile, status: request.status))
        }
        return results
    }
    
    func confirmedHits(for requesterID: String, upcoming: Bool) async throws -> [ConfirmedHit] {
        guard let snapshot = try? await db.collection(FirestoreKeys.Collections.hitrequests)
            .whereField(FirestoreKeys.HitRequestFields.requesterID, isEqualTo: requesterID)
            .whereField(FirestoreKeys.HitRequestFields.status, isEqualTo: HitRequestStatus.accepted.rawValue)
            .getDocuments()
        else { return [] }

        let postID = snapshot.documents.compactMap {
            $0.data()[FirestoreKeys.HitRequestFields.postID] as? String
        }
        return await fetchConfirmedHits(for: postID, upcoming: upcoming)
    }

    private func fetchConfirmedHits(for postID: [String], upcoming: Bool) async -> [ConfirmedHit] {
        let hits: [ConfirmedHit] = await withTaskGroup(of: ConfirmedHit?.self) { group in
            for id in postID {
                group.addTask {
                    guard let doc = try? await self.db.collection(FirestoreKeys.Collections.posts).document(id).getDocument(),
                          let data = doc.data()
                    else { return nil }

                    let timestamp = data[FirestoreKeys.PostFields.date] as? Timestamp

                    return ConfirmedHit(
                        id: id,
                        posterName: data[FirestoreKeys.PostFields.posterName] as? String ?? "",
                        posterUTR: data[FirestoreKeys.PostFields.posterUTR] as? Double,
                        posterUSTA: data[FirestoreKeys.PostFields.posterUSTA] as? Double,
                        location: data[FirestoreKeys.PostFields.location] as? String ?? "",
                        date: timestamp?.dateValue() ?? Date(),
                        extraInfo: data[FirestoreKeys.PostFields.extraInfo] as? String ?? "",
                        numberOfPeople: data[FirestoreKeys.PostFields.numberOfPeople] as? Int ?? 0,
                        profilePictureURL: data[FirestoreKeys.PostFields.profilePictureURL] as? String,
                        latitude: data[FirestoreKeys.PostFields.latitude] as? Double,
                        longitude: data[FirestoreKeys.PostFields.longitude] as? Double
                    )
                }
            }

            var results: [ConfirmedHit] = []
            for await hit in group {
                if let hit {
                    results.append(hit)
                }
            }
            return results
        }

        let filtered = hits.filter { upcoming ? $0.date >= Date() : $0.date < Date() }
        return upcoming ? filtered.sorted { $0.date < $1.date } : filtered.sorted { $0.date > $1.date }
    }
    
    func fetchExistingRequests() async -> [String] {
        guard let uid = Auth.auth().currentUser?.uid else { return [] }
        guard let snapshot = try? await db.collection(FirestoreKeys.Collections.hitrequests)
            .whereField(FirestoreKeys.HitRequestFields.requesterID, isEqualTo: uid)
            .whereField(FirestoreKeys.HitRequestFields.status, isEqualTo: HitRequestStatus.pending.rawValue)
            .getDocuments()
        else { return [] }

        return snapshot.documents.compactMap {
            $0.data()[FirestoreKeys.HitRequestFields.postID] as? String
        }
    }

    // Profiles of users accepted to one specific post
    func fetchAcceptedRequest(postID: String) async -> [HitRequestProfile] {
        guard let snapshot = try? await db.collection(FirestoreKeys.Collections.hitrequests)
            .whereField(FirestoreKeys.HitRequestFields.postID, isEqualTo: postID)
            .whereField(FirestoreKeys.HitRequestFields.status, isEqualTo: HitRequestStatus.accepted.rawValue)
            .getDocuments()
        else { return [] }

        let requesterID = snapshot.documents.compactMap { doc -> (userID: String, documentID: String, status: HitRequestStatus)? in
            guard let requesterID = doc.data()[FirestoreKeys.HitRequestFields.requesterID] as? String,
                  let statusRaw = doc.data()[FirestoreKeys.HitRequestFields.status] as? String,
                  let status = HitRequestStatus(rawValue: statusRaw)
            else { return nil }
            return (userID: requesterID, documentID: doc.documentID, status: status)
        }
        return await fetchProfiles(for: requesterID)
    }

    // Post IDs the signed-in userhas been accepted to
    func fetchAcceptedRequests() async -> [String] {
        guard let uid = Auth.auth().currentUser?.uid else { return [] }
        guard let snapshot = try? await db.collection(FirestoreKeys.Collections.hitrequests)
            .whereField(FirestoreKeys.HitRequestFields.requesterID, isEqualTo: uid)
            .whereField(FirestoreKeys.HitRequestFields.status, isEqualTo: HitRequestStatus.accepted.rawValue)
            .getDocuments()
        else { return [] }
        
        return snapshot.documents.compactMap {
            $0.data()[FirestoreKeys.HitRequestFields.postID] as? String
        }
    }
}
