//
//  FakeCurrentUserService.swift
//  NetWorkTests
//

@testable import NetWork
import Foundation

actor FakeCurrentUserService: CurrentUserServicing {
    private(set) var updateCount = 0
    private(set) var lastSavedProfilePictureURL: String?

    var profileToReturn: UserProfile
    var errorToThrow: Error? = nil

    init(
        profileToReturn: UserProfile = UserProfile(
            name: "Test Player",
            UTR: 0,
            USTA: 0,
            usualSpot: nil,
            bio: nil,
            birthday: nil,
            profilePictureURL: nil
        ),
        errorToThrow: Error? = nil
    ) {
        self.profileToReturn = profileToReturn
        self.errorToThrow = errorToThrow
    }

    func updateProfile(name: String,
                       UTR: Double,
                       USTA: Double,
                       usualSpot: String,
                       bio: String,
                       profilePictureURL: String) async throws {
        updateCount += 1
        lastSavedProfilePictureURL = profilePictureURL
        if let errorToThrow {
            throw errorToThrow
        }
    }

    func fetchUserProfile() async throws -> UserProfile {
        if let errorToThrow {
            throw errorToThrow
        }
        return profileToReturn
    }
}
