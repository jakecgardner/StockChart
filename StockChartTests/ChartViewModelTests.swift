//
//  ChartViewModelTests.swift
//  StockChart
//
//  Created by jake on 11/26/26.
//

import Testing
@testable import StockChart
internal import Foundation

@MainActor
struct ChartViewModelTests {
    @Test func oneMinuteCandle() async throws {
        var dateComponents = DateComponents()
        dateComponents.year = 2026
        dateComponents.month = 1
        dateComponents.day = 1
        dateComponents.hour = 9
        dateComponents.minute = 32
        dateComponents.second = 53
        let date = Calendar.current.date(from: dateComponents)!
        
        let floored = date.floorToMinuteCandle(for: 60)
        let flooredComponents = Calendar.current.dateComponents([.minute, .second], from: floored)
        
        #expect(flooredComponents.minute == 32)
        #expect(flooredComponents.second == 0)
    }
    
    @Test func fiveMinuteCandle() async throws {
        var dateComponents = DateComponents()
        dateComponents.year = 2026
        dateComponents.month = 1
        dateComponents.day = 1
        dateComponents.hour = 9
        dateComponents.minute = 32
        dateComponents.second = 53
        let date = Calendar.current.date(from: dateComponents)!
        
        let floored = date.floorToMinuteCandle(for: 300)
        let flooredComponents = Calendar.current.dateComponents([.minute, .second], from: floored)

        #expect(flooredComponents.minute == 30)
        #expect(flooredComponents.second == 0)
    }
    
    @Test func secondOneMinuteCandle() async throws {
        var dateComponents = DateComponents()
        dateComponents.year = 2026
        dateComponents.month = 1
        dateComponents.day = 1
        dateComponents.hour = 9
        dateComponents.minute = 32
        dateComponents.second = 53
        let date = Calendar.current.date(from: dateComponents)!
        
        let floored = date.floorToMinuteCandle(for: 60)
        let epoch = floored.epochCandleStart(for: 60, epoch: 1)
        let epochComponents = Calendar.current.dateComponents([.minute, .second], from: epoch)
        
        #expect(epochComponents.minute == 33)
        #expect(epochComponents.second == 0)
    }
    
    @Test func thirdFiveMinuteCandle() async throws {
        var dateComponents = DateComponents()
        dateComponents.year = 2026
        dateComponents.month = 1
        dateComponents.day = 1
        dateComponents.hour = 9
        dateComponents.minute = 32
        dateComponents.second = 53
        let date = Calendar.current.date(from: dateComponents)!
        
        let floored = date.floorToMinuteCandle(for: 300)
        let epoch = floored.epochCandleStart(for: 300, epoch: 2)
        let epochComponents = Calendar.current.dateComponents([.minute, .second], from: epoch)

        #expect(epochComponents.minute == 40)
        #expect(epochComponents.second == 0)
    }
}
