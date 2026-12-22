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
    
    @Test func isSavingResets() async {
        let cardService = FakeBusinessCardService()
        let photoService = FakePhotoUploader()
        let viewModel = EditServiceViewModel(service: cardService, photoUploader: photoService)
        
        await viewModel.saveBusinessCard()
        
        #expect(viewModel.isSaving == false)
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
    
    @Test func failedSaveShowsError() async {
        let cardService = FakeBusinessCardService(errorToThrow: URLError(.badServerResponse))
        let photoService = FakePhotoUploader()
        let viewModel = EditServiceViewModel(service: cardService, photoUploader: photoService)
        
        await viewModel.saveBusinessCard()
        
        #expect(viewModel.errorMessage == "Could not save")
        #expect(viewModel.showErrorAlert == true)
        #expect(viewModel.isSaving == false)
    }
    
    @Test func photoUploadFailShowsError() async {
        let cardService = FakeBusinessCardService()
        let photoService = FakePhotoUploader(urlToReturn: nil)
        let viewModel = EditServiceViewModel(service: cardService, photoUploader: photoService)
        
        await viewModel.saveBusinessCard()
        
        #expect(viewModel.errorMessage == "Could not change background photo")
        #expect(viewModel.showErrorAlert == true)
        #expect(await cardService.saveCount == 0)
    }
    
    @Test func saveUsesUploadedPhotoURL() async {
        let uploadedURL = "https://example.com/background.jpg"
        let cardService = FakeBusinessCardService()
        let photoService = FakePhotoUploader(urlToReturn: uploadedURL)
        let viewModel = EditServiceViewModel(service: cardService, photoUploader: photoService)
        
        await viewModel.saveBusinessCard()
        
        #expect(await cardService.lastSavedBackgroundPic == uploadedURL)
    }
    
    @Test func fetchCardPicksMatchingServiceType() async {
        let stringingCard = makeCard(id: "card-1", serviceType: .stringing, city: "Boston", pricing: 40)
        let lessonCard = makeCard(id: "card-2", serviceType: .lessons, city: "Malden", pricing: 130)
        
        let cardService = FakeBusinessCardService(cardsToReturn: [stringingCard, lessonCard])
        let photoService = FakePhotoUploader()
        let viewModel = EditServiceViewModel(service: cardService, photoUploader: photoService)
        
        await viewModel.fetchUserCard(for: .lessons)
        
        #expect(viewModel.city == "Malden")
        #expect(viewModel.pricing == 130)
    }
    
    // MARK: - Helpers
    
    private func makeCard(id: String,
                          serviceType: ServiceType,
                          city: String = "Test City B",
                          pricing: Int = 50
    ) -> BusinessCard {
        BusinessCard(
            id: id,
            userID: "test-user",
            isActive: true,
            
            serviceType: serviceType,
            pricing: pricing,
            
            city: city,
            likeCount: 0,
            
            description: "",
            tags: [],

            phoneNumber: nil,
            email: nil,
            insta: nil,
            
            cardName: "Test player",
            profilePicture: nil,
            backgroundPic: nil
        )
    }
}
