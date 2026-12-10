//
//  DateTimingTests.swift
//  NetWork
//
//  Created by Rezka Yuspi on 12/10/26.
//

import Testing
@testable import NetWork
import Foundation

struct DateTimingTests {
    @Test func dateHasNotPassed() {
        let value = Date().addingTimeInterval(3600)
        let result = value.hasPassed
        #expect(result == false)
    }
    
    @Test func dateHasPassed() {
        let value = Date().addingTimeInterval(-100)
        let result = value.hasPassed
        #expect(result == true)
    }
    
    @Test func hitIsWithin() {
        let hitTime = Date().addingTimeInterval(1800)
        #expect(hitTime.isWithin(3600) == true)
    }
    
    @Test func hitIsNotWithin() {
        let hitTime = Date().addingTimeInterval(7200)
        #expect(hitTime.isWithin(3600) == false)
    }
    
    // isWithin only checks that the window has started, so past hits return true.
    // Callers combine it with !hasPassed to exclude them.
    @Test func hitIsPassedWithin() {
        let hitTime = Date().addingTimeInterval(-7200)
        #expect(hitTime.isWithin(3600) == true)
    }
}
