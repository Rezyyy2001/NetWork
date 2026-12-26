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
}
