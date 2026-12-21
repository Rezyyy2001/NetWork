//
//  EditServiceViewModelTests.swift
//  NetWork
//
//  Created by Rezka Yuspi on 12/21/26.
//

import Testing
import Foundation
@testable import NetWork

@MainActor
struct EditServiceViewModelTests {
    @Test func saveSuccessClosesEditing() async {
        // Given
        let cardService = FakeBusinessCardService()
        let photoService = FakePhotoUploader()
        let viewModel = EditServiceViewModel(service: cardService, photoUploader: photoService)
        viewModel.isEditingService = true
        // When
        await viewModel.saveBusinessCard()
        // Then
        #expect(viewModel.isEditingService == false)
    }
    
    @Test func doubleSaveOnlySavesOnce() async {
        let cardService = FakeBusinessCardService()
        let photoService = FakePhotoUploader()
        let viewModel = EditServiceViewModel(service: cardService, photoUploader: photoService)
        
        async let first: Void = viewModel.saveBusinessCard()
        async let second: Void = viewModel.saveBusinessCard()
        _ = await (first, second)
        
        #expect(await cardService.saveCount == 1)
    }
}
