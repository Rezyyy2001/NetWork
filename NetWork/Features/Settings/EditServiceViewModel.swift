//
//  EditServiceViewModel.swift
//  NetWork
//
//  Created by Rezka Yuspi on 7/14/26.
//

import Foundation
import UIKit

@MainActor
final class EditServiceViewModel: ObservableObject {
    
    @Published var isActive: Bool = false
    @Published var serviceType: ServiceType = .stringing
    @Published var pricing: Int = 0
    @Published var city: String = ""
    @Published var description: String = ""
    @Published var selectedTags: [ServiceTag] = []
    @Published var phoneNumber: String = ""
    @Published var email: String = ""
    @Published var insta: String = ""
    @Published var backgroundPic: String? = nil
    
    @Published var selectedBackgroundPic: UIImage? = nil
    
    @Published var errorMessage: String = ""
    @Published var showErrorAlert: Bool = false
    
    @Published var isEditingService: Bool = false
    
    @Published var selectedServiceType: ServiceType? = nil

    @Published var isSaving = false

    private var cardID: String? = nil
    
    private let service: any BusinessCardServicing
    private let photoUploader: any PhotoUploading

    init(service: any BusinessCardServicing = BusinessCardService(),
         photoUploader: any PhotoUploading = PhotoUploadService()) {
        self.service = service
        self.photoUploader = photoUploader
    }

    func saveBusinessCard() async {
        guard !isSaving else { return }
        isSaving = true
        defer { isSaving = false }
        do {
            guard let bgURL = await changePhoto() else {
                self.errorMessage = "Could not change background photo"
                self.showErrorAlert = true
                return
            }
            
            try await service.saveBusinessCard(
                cardID: cardID,
                isActive: isActive,
                city: city,
                serviceType: serviceType.rawValue,
                pricing: pricing,
                description: description,
                tags: selectedTags.map { $0.rawValue },
                phoneNumber: phoneNumber,
                email: email,
                insta: insta,
                backgroundPic: bgURL)
            
            self.isEditingService = false
        } catch {
            errorMessage = "Could not save"
            showErrorAlert = true
        }
    }
    
    func fetchUserCard(for serviceType: ServiceType) async {
        do {
            let cards = try await service.fetchUserCard()
            apply(cards.first(where: { $0.serviceType == serviceType }))
        } catch {
            errorMessage = "Could not find card"
            showErrorAlert = true
        }
    }

    private func apply(_ card: BusinessCard?) {
        cardID = card?.id
        self.isActive = card?.isActive ?? false
        self.city = card?.city ?? ""
        self.pricing = card?.pricing ?? 0
        self.description = card?.description ?? ""
        self.selectedTags = card?.tags ?? []
        self.phoneNumber = card?.phoneNumber ?? ""
        self.email = card?.email ?? ""
        self.insta = card?.insta ?? ""
        self.backgroundPic = card?.backgroundPic
    }
    
    func changePhoto() async -> String? {
        await photoUploader.upload(
            selectedBackgroundPic,
            to: .businessCardBackground,
            fallback: backgroundPic
        )
    }
}
