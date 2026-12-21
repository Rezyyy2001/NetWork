//
//  FakePhotoUploader.swift
//  NetWorkTests
//

@testable import NetWork
import UIKit

struct FakePhotoUploader: PhotoUploading {
    var urlToReturn: String? = "https://example.com/background.jpg"

    func upload(_ image: UIImage?, to destination: PhotoDestination, fallback: String?) async -> String? {
        urlToReturn
    }
}
