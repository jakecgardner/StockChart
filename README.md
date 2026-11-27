# StockChart

A real-time client for financial market data.

<img src="stockchart.gif" width="240" height="522">

## Why I built this

One day, the charting software I use stopped receiving data during the market session.
I realized I had no (free) alternative. So I built this partly for utility, partly for fun, partly as a code sample.

*No code generation was used in this project.*

## Features

- Search-as-you-type for market symbols
- Save stock symbols to the watchlist
- Real-time candlestick chart for one symbol

## Tech stack

- Swift 6 / SwiftUI
- MVVM
- URLSession (REST and WebSocket)
- Keychain
- async/await, Task, AsyncStream, Actor
- SwiftData
- Swift Charts
- Swift Testing

## Setup

Running this app requires a Finnhub API key (registration is free), to be inserted in StockChartApp.swift.

## Architecture

Some key decisions:

- Viewmodel dependencies are constructor-injected to facilitate unit testing
- Endpoint URLs and api key read from Keychain
- Wrap Keychain operations in an actor to not block the caller
- Search symbol cache saved in an actor for thread-safe, serial access
- WebSocket service provides received events in an AsyncStream for buffering and backpressure

## Todo

- Chart pan/pinch-to-zoom
- Changing symbol, candlestick interval (1m, 5m, 15m) on the chart
- Real-time price updates on the watchlist
