//
//  ChartView.swift
//  StockChart
//
//  Created by jake on 11/20/26.
//

import SwiftUI
import Charts

struct CandleMark<X: Plottable>: ChartContent {
    let x: PlottableValue<X>
    let low: Decimal
    let high: Decimal
    let open: Decimal
    let close: Decimal
    let isPlaceholder: Bool
    
    var body: some ChartContent {
        if open == close {
            RectangleMark(
                x: x,
                yStart: .value("Opening tick", open - 0.0025),
                yEnd: .value("Opening tick", open  + 0.0025),
                width: 32
            )
            .foregroundStyle(isPlaceholder ? .white : .gray)
            RectangleMark(
                x: x,
                yStart: .value("Low", low),
                yEnd: .value("High", high),
                width: 2
            )
            .foregroundStyle(isPlaceholder ? .white : .gray)
        } else {
            RectangleMark(
                x: x,
                yStart: .value("Open", open),
                yEnd: .value("Close", close),
                width: 32
            )
            .foregroundStyle(close > open ? .green : .red)
            RectangleMark(
                x: x,
                yStart: .value("Low", low),
                yEnd: .value("High", high),
                width: 2
            )
            .foregroundStyle(close > open ? .green : .red)
        }
    }
}

struct ChartView: View {
    @State var viewModel: ChartViewModel
    
    init(viewModel: ChartViewModel) {
        self.viewModel = viewModel
    }
    
    struct ChartStat: View {
        let label: String
        let value: Decimal
        
        var body: some View {
            VStack(alignment: .leading) {
                Text(label)
                    .fontWeight(.semibold)
                if value == 0 {
                    Text("-")
                } else {
                    Text(value.formatted(.currency(code: "US")))
                }
            }
        }
    }

    var body: some View {
        VStack {
            if viewModel.status == ChartViewStatus.connecting {
                ContentUnavailableView("Connecting", systemImage: "phone.connection")
            } else {
                HStack(alignment: .center) {
                    HStack(alignment: .center) {
                        ChartStat(
                            label: "Open",
                            value: viewModel.candles[viewModel.epoch].open,
                        )
                        ChartStat(
                            label: "Low",
                            value: viewModel.candles[viewModel.epoch].low,
                        )
                        ChartStat(
                            label: "High",
                            value: viewModel.candles[viewModel.epoch].high,
                        )
                        ChartStat(
                            label: "Close",
                            value: viewModel.candles[viewModel.epoch].close,
                        )
                    }
                    
                    Spacer()
                    
                    if viewModel.lastPrice == 0 {
                        Text("-")
                            .font(.title)
                    } else {
                        Text(viewModel.lastPrice.formatted(.currency(code: "US")))
                            .font(.title)
                    }
                }
                .padding(.horizontal, 10)
                
                Chart(viewModel.candles) { candle in
                    CandleMark(
                        x: .value("Date", candle.startDate),
                        low: candle.low,
                        high: candle.high,
                        open: candle.open,
                        close: candle.close,
                        isPlaceholder: candle.isPlaceholder
                    )
                }
                .chartYScale(domain: (viewModel.minPrice ?? 0) ... (viewModel.maxPrice ?? 1))
            }
            
        }
        .navigationTitle(viewModel.symbol)
        .task {
            await viewModel.connect()
        }
    }
}
