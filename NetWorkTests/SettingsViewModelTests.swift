//
//  SettingsViewModelTests.swift
//  NetWork
//
//  Created by Rezka Yuspi on 12/26/26.
//

import Testing
import Foundation
@testable import NetWork

@MainActor
struct SettingsViewModelTests {
    @Test func saveSuccessClosesEditing() async {
        let authState = AuthState()
        let currentUserService = FakeCurrentUserService()
        let photoService = FakePhotoUploader()
        let viewModel = SettingsViewModel(authState: authState,
                                          service: currentUserService,
                                          photoUploader: photoService)
        viewModel.isEditingProfile = true
        await viewModel.saveProfile()
        #expect(viewModel.isEditingProfile == false)
    }
    
    @Test func isSavingResets() async {
        let authState = AuthState()
        let currentUserService = FakeCurrentUserService()
        let photoService = FakePhotoUploader()
        let viewModel = SettingsViewModel(authState: authState,
                                          service: currentUserService,
                                          photoUploader: photoService)
        await viewModel.saveProfile()
        
        #expect(viewModel.isSaving == false)
    }
    
    @Test func doubleSaveOnlySavesOnce() async {
        let authState = AuthState()
        let currentUserService = FakeCurrentUserService()
        let photoService = FakePhotoUploader()
        let viewModel = SettingsViewModel(authState: authState,
                                          service: currentUserService,
                                          photoUploader: photoService)
        async let first: Void = viewModel.saveProfile()
        async let second: Void = viewModel.saveProfile()
        _ = await (first, second)
        
        #expect(await currentUserService.updateCount == 1)
    }
    
    @Test func failedSaveShowsError() async {
        let authState = AuthState()
        let currentUserService = FakeCurrentUserService(errorToThrow: URLError(.badServerResponse))
        let photoService = FakePhotoUploader()
        let viewModel = SettingsViewModel(authState: authState,
                                          service: currentUserService,
                                          photoUploader: photoService)
        
        await viewModel.saveProfile()
        #expect(viewModel.errorMessage == "Could not save profile")
        #expect(viewModel.showErrorAlert == true)
        #expect(viewModel.isSaving == false)
    }
    
    @Test func photoUploadFailureShowsError() async {
        let authState = AuthState()
        let currentUserService = FakeCurrentUserService()
        let photoService = FakePhotoUploader(urlToReturn: nil)
        let viewModel = SettingsViewModel(authState: authState,
                                          service: currentUserService,
                                          photoUploader: photoService)
        
        await viewModel.saveProfile()
        #expect(viewModel.errorMessage == "Could not change photo")
        #expect(viewModel.showErrorAlert == true)
        #expect(await currentUserService.updateCount == 0)
    }
    
    @Test func saveUsesUploadedPhotoURL() async {
        let uploadedURL = "https://example.com/background.jpg"
        let authState = AuthState()
        let currentUserService = FakeCurrentUserService()
        let photoService = FakePhotoUploader(urlToReturn: uploadedURL)
        let viewModel = SettingsViewModel(authState: authState,
                                          service: currentUserService,
                                          photoUploader: photoService)
        await viewModel.saveProfile()
        #expect(await currentUserService.lastSavedProfilePictureURL == uploadedURL)
    }
}
