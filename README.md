# StockChart

A real-time client for financial market data.

<img src="stockchart.gif" width="240" height="522">

## Why I built this

One day, the charting software I use stopped receiving data during the market session.
I realized I had no (free) alternative. So I built this partly for utility, partly for fun, partly as a code sample.

*No code generation was used in this project.*

## Features

- Search for market symbols and add to the watchlist
- Open real-time candlestick chart for one symbol

## Tech stack

- Swift 6 / SwiftUI
- MVVM
- URLSession (REST and WebSocket)
- async/await, Task, AsyncStream
- SwiftData
- Swift Charts
- Swift Testing

## Setup

Running this app requires a Finnhub API key (registration is free), to be inserted in StockChartApp.swift.

## Todo

- Chart pan/pinch-to-zoom
- Changing symbol, candlestick interval (1m, 5m, 15m) on the chart
- Real-time price updates on the watchlist
