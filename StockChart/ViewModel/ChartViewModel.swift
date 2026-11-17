//
//  ChartViewModel.swift
//  StockChart
//
//  Created by jake on 11/20/26.
//

import SwiftUI

struct Candle: Identifiable, Equatable {
    var id: String
    let sequenceId: Int
    
    let startDate: Date
    let startTimestamp: TimeInterval
    
    let open: Decimal
    let close: Decimal
    var low: Decimal
    var high: Decimal
    
    let isPlaceholder: Bool
}

enum ChartViewStatus {
    case connecting
    case connected
}

@Observable
final class ChartViewModel {
    @ObservationIgnored
    private let websocketService: FinnhubWebSocketService

    var status: ChartViewStatus = .connecting
    var candles: [Candle] = []
    var lastPrice: Decimal = 0.0
    var symbol: String
    let chartStartDate: Date
    var candleDurationInSeconds: TimeInterval
    var epoch: Int = 0
    let visibleCandles = 8
    var minPrice: Decimal?
    var maxPrice: Decimal?
    
    init(symbol: String, candleDurationInSeconds: TimeInterval = 60) {
        self.symbol = symbol
        self.websocketService = FinnhubWebSocketService()
        self.candleDurationInSeconds = candleDurationInSeconds
        self.chartStartDate = Date().floorToMinuteCandle(for: candleDurationInSeconds)
        self.candles = initializeChart()
    }

    func connect() async {
        do {
            try await self.websocketService.connect()
            await monitorStatus()
        } catch {
            print(error.localizedDescription)
        }
    }
    
    func monitorStatus() async {
        for await update in self.websocketService.statusStream {
            if update == .connected {
                self.status = .connected
                await self.subscribe()
                break
            }
        }
    }

    func subscribe() async {
        do {
            try await self.websocketService.subscribe(symbol: self.symbol)
            await self.receiveData()
        } catch {
            print(error.localizedDescription)
        }
    }

    func receiveData() async {
        let stream = self.websocketService.responseStream()
        for await ticks in stream {
            await self.handleTicks(ticks)
        }
    }

    private func handleTicks(_ ticks: [Tick]) async {
        for tick in ticks {
            minPrice = min(minPrice ?? Decimal(integerLiteral: Int.max), tick.price)
            maxPrice = max(maxPrice ?? 0, tick.price)
            lastPrice = tick.price
            
            if candles[epoch].isPlaceholder {
                let newCandle = Candle(
                    id: candles[epoch].id,
                    sequenceId: candles[epoch].sequenceId,
                    startDate: candles[epoch].startDate,
                    startTimestamp: candles[epoch].startTimestamp,
                    open: tick.price,
                    close: tick.price,
                    low: tick.price,
                    high: tick.price,
                    isPlaceholder: false
                )
                candles[epoch] = newCandle
            } else if tick.timestamp < candles[epoch].startTimestamp + candleDurationInSeconds {
                let newCandle = Candle(
                    id: candles[epoch].id,
                    sequenceId: candles[epoch].sequenceId,
                    startDate: candles[epoch].startDate,
                    startTimestamp: candles[epoch].startTimestamp,
                    open: candles[epoch].open,
                    close: tick.price,
                    low: min(candles[epoch].low, tick.price),
                    high: max(candles[epoch].high, tick.price),
                    isPlaceholder: false
                )
                candles[epoch] = newCandle
            } else {
                let nextCandleStart = chartStartDate.epochCandleStart(for: candleDurationInSeconds, epoch: epoch + 1)
                // API provides UNIX timestamp in milliseconds; Date provides it in seconds
                let nextCandleStartTimestamp = nextCandleStart.timeIntervalSince1970 * 1000
                let newCandle = Candle(
                    id: "\(nextCandleStartTimestamp)",
                    sequenceId: epoch,
                    startDate: nextCandleStart,
                    startTimestamp: nextCandleStartTimestamp,
                    open: tick.price,
                    close: tick.price,
                    low: tick.price,
                    high: tick.price,
                    isPlaceholder: false
                )
                epoch += 1
                if epoch < visibleCandles {
                    candles[epoch] = newCandle
                } else {
                    candles.append(newCandle)
                }
            }
        }
    }
    
    private func initializeChart() -> [Candle] {
        var candles: [Candle] = []
        for i in 1...visibleCandles {
            let nextCandleStart = chartStartDate.epochCandleStart(for: candleDurationInSeconds, epoch: i)
            let nextCandleStartTimestamp = nextCandleStart.timeIntervalSince1970 * 1000
            let newCandle = Candle(
                id: "\(nextCandleStartTimestamp)",
                sequenceId: i,
                startDate: nextCandleStart,
                startTimestamp: nextCandleStartTimestamp,
                open: 0,
                close: 0,
                low: 0,
                high: 0,
                isPlaceholder: true
            )
            candles.append(newCandle)
        }
        return candles
    }
}

extension Date {
    func floorToMinuteCandle(for durationInSeconds: TimeInterval) -> Date {
        var nowComponents = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: self)
        let modValue = Int(durationInSeconds) / 60
        if modValue > 0 {
            nowComponents.minute = nowComponents.minute! - (nowComponents.minute ?? 0) % modValue
        }
        
        return Calendar.current.date(from: nowComponents)!
    }
    
    func epochCandleStart(for durationInSeconds: TimeInterval, epoch: Int) -> Date {
        var next = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: self)
        let diffInSeconds = Double(epoch) * durationInSeconds
        
        if diffInSeconds >= 60 {
            let minuteDiff = Int(diffInSeconds) / 60
            next.minute = next.minute! + minuteDiff
        }
        
        return Calendar.current.date(from: next)!
    }
}
