//
//  FakeBusinessCardService.swift
//  NetWorkTests
//

@testable import NetWork
import Foundation

actor FakeBusinessCardService: BusinessCardServicing {
    private(set) var saveCount = 0
    private(set) var lastSavedBackgroundPic: String?

    var cardsToReturn: [BusinessCard] = []
    var errorToThrow: Error? = nil

    init(cardsToReturn: [BusinessCard] = [], errorToThrow: Error? = nil) {
        self.cardsToReturn = cardsToReturn
        self.errorToThrow = errorToThrow
    }

    func saveBusinessCard(cardID: String?,
                          isActive: Bool,
                          city: String,
                          serviceType: String,
                          pricing: Int,
                          description: String,
                          tags: [String],
                          phoneNumber: String?,
                          email: String?,
                          insta: String?,
                          backgroundPic: String?) async throws {
        saveCount += 1
        lastSavedBackgroundPic = backgroundPic
        if let errorToThrow {
            throw errorToThrow
        }
    }

    func fetchUserCard() async throws -> [BusinessCard] {
        if let errorToThrow {
            throw errorToThrow
        }
        return cardsToReturn
    }
}
