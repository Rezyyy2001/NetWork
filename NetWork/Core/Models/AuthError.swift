//
//  AuthError.swift
//  NetWork
//

import Foundation

enum AuthError: LocalizedError {
    case notSignedIn

    var errorDescription: String? {
        switch self {
        case .notSignedIn:
            return "You're not signed in. Please log in again."
        }
    }
}
