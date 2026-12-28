//
//  SettingsViewModel.swift
//  NetWork
//
//  Created by Rezka Yuspi on 3/13/26.
//

import Foundation
import UIKit

@MainActor
final class SettingsViewModel: ObservableObject, UserProfileDataProvider {
    
    @Published var isEditingProfile: Bool = false
    
    @Published var displayName: String = ""
    @Published var utr: Double = 0.0
    @Published var usta: Double = 0.0
    @Published var usualSpot: String? = nil
    @Published var bio: String? = nil
    @Published var birthday: Date? = nil
    @Published var profilePictureURL: String? = nil
    
    @Published var uid: String = ""
    
    @Published var showErrorAlert = false
    @Published var errorMessage = ""
    
    @Published var selectedImage: UIImage? = nil

    @Published var isSaving = false
    
    private let authState: AuthState
    private let service: any CurrentUserServicing
    private let photoUploader: any PhotoUploading

    init(authState: AuthState,
         service: any CurrentUserServicing = CurrentUserService.shared,
         photoUploader: any PhotoUploading = PhotoUploadService()) {
        self.authState = authState
        self.service = service
        self.photoUploader = photoUploader
    }

    func fetchCurrentUserProfile() async {
        do {
            let profile = try await service.fetchUserProfile()
            apply(profile)
        } catch {
            self.errorMessage = "Could not find user"
            self.showErrorAlert = true
        }
    }
    
    func signOut() {
        do {
            try AuthenticationManager.shared.signOut()
            authState.isAuthenticated = false
        } catch {
            self.errorMessage = "Error signing out: \(error.localizedDescription)"
            self.showErrorAlert = true
        }
    }
    
    // EditProfileSection will be using this function
    func saveProfile() async {
        guard !isSaving else { return }
        isSaving = true
        defer { isSaving = false }
        do {
            guard let photoURL = await changePhoto() else {
                self.errorMessage = "Could not change photo"
                self.showErrorAlert = true
                return
            }
            
            try await service.updateProfile(
                name: displayName,
                UTR: utr,
                USTA: usta,
                usualSpot: usualSpot ?? "",
                bio: bio ?? "",
                profilePictureURL: photoURL
            )
            self.isEditingProfile = false
        } catch {
            self.errorMessage = "Could not save profile"
            self.showErrorAlert = true
        }
    }
    
    func changePhoto() async -> String? {
        await photoUploader.upload(
            selectedImage,
            to: .profilePicture,
            fallback: profilePictureURL
        )
    }
}
