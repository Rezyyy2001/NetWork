//
//  PhotoUploadService.swift
//  NetWork
//
//  Created by Rezka Yuspi on 11/29/26.
//

import Foundation
import FirebaseStorage
import UIKit

/// Where an uploaded photo is stored. The signed-in user's ID is filled in by the uploader.
enum PhotoDestination: Sendable {
    case profilePicture
    case businessCardBackground

    func path(for uid: String) -> String {
        switch self {
        case .profilePicture:
            return "users/\(uid).jpg"
        case .businessCardBackground:
            return "businessCards/\(uid)/background.jpg"
        }
    }
}

protocol PhotoUploading: Sendable {
    /// Uploads `image` and returns its download URL, `fallback` if there's no image, or `nil` on failure.
    func upload(_ image: UIImage?, to destination: PhotoDestination, fallback: String?) async -> String?
}

struct PhotoUploadService: PhotoUploading {
    func upload(_ image: UIImage?, to destination: PhotoDestination, fallback: String?) async -> String? {
        guard let uid = AuthenticationManager.shared.currentUserID else { return nil }
        return await Self.upload(image, to: destination.path(for: uid), fallback: fallback)
    }

    private static func upload(_ image: UIImage?, to path: String, fallback: String?) async -> String? {
        guard let image, let data = image.jpegData(compressionQuality: 0.8) else {
            return fallback
        }
        let storageRef = Storage.storage().reference().child(path)
        do {
            _ = try await storageRef.putDataAsync(data)
            let url = try await storageRef.downloadURL()
            return url.absoluteString
        } catch {
            return nil
        }
    }
}
