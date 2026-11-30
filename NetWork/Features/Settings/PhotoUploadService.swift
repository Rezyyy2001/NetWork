//
//  PhotoUploadService.swift
//  NetWork
//
//  Created by Rezka Yuspi on 11/29/26.
//

import Foundation
import FirebaseStorage
import UIKit

struct PhotoUploadService: Sendable {
    static func upload(_ image: UIImage?, to path: String, fallback: String?) async -> String? {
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
