//
//  FinnhubWebSocketService.swift
//  StockChart
//
//  Created by jake on 11/19/26.
//

import Foundation

enum FinnhubWebSocketServiceError: Error {
    case missingURL
    case missingAPIKey
    case connectFailure
    case decodeFailure
    case encodeFailure
    case notConnected
    case subscriptionFailure
    case unknownMessageType
}

enum FinnhubWebSocketServiceStatus {
    case connected
    case disconnected
    case error
}

struct FinnhubWebSocketSubscription: Encodable {
    let type: String = "subscribe"
    let symbol: String
}

final class FinnhubWebSocketService: NSObject {
    private var websocketTask: URLSessionWebSocketTask?

    private var socketStatus: FinnhubWebSocketServiceStatus = .disconnected
    private var statusContinuation: AsyncStream<FinnhubWebSocketServiceStatus>.Continuation?

    deinit {
        self.websocketTask?.cancel(with: .normalClosure, reason: nil)
    }

    lazy var statusStream: AsyncStream<FinnhubWebSocketServiceStatus> = {
        return AsyncStream<FinnhubWebSocketServiceStatus> { continuation in
            self.statusContinuation = continuation
        }
    }()

    func connect() async throws {
        guard let websocketAddress = try KeychainService.get(key: "finnhub_websocketURL") else {
            throw FinnhubWebSocketServiceError.missingURL
        }
        
        guard let apiKey = try KeychainService.get(key: "finnhub_apiKey") else {
            throw FinnhubWebSocketServiceError.missingAPIKey
        }

        guard let webSocketURL = URL(string: websocketAddress) else {
            throw FinnhubWebSocketServiceError.connectFailure
        }

        var urlComponents = URLComponents(url: webSocketURL, resolvingAgainstBaseURL: true)
        urlComponents?.queryItems = [URLQueryItem(name: "token", value: apiKey)]
        
        guard let url = urlComponents?.url else {
            throw FinnhubWebSocketServiceError.connectFailure
        }
        
        self.websocketTask = URLSession.shared.webSocketTask(with: url)
        self.websocketTask?.delegate = self
        self.websocketTask?.resume()
    }

    func subscribe(symbol: String) async throws {
        guard self.socketStatus == .connected else {
            throw FinnhubWebSocketServiceError.notConnected
        }

        do {
            let subscription = FinnhubWebSocketSubscription(symbol: symbol)
            guard let data = try? JSONEncoder().encode(subscription), let encoded = String(data: data, encoding: .utf8) else {
                throw FinnhubWebSocketServiceError.encodeFailure
            }
            
            let message = URLSessionWebSocketTask.Message.string(encoded)
            try await self.websocketTask?.send(message)
        } catch {
            print(error.localizedDescription)
            throw FinnhubWebSocketServiceError.subscriptionFailure
        }
    }

    func responseStream() -> AsyncStream<[Tick]> {
        return AsyncStream<[Tick]> { [weak self] continuation in
            let task = Task {
                while !Task.isCancelled {
                    if let message = try? await self?.websocketTask?.receive() {
                        if let ticks = await self?.processMessage(message) {
                            continuation.yield(ticks)
                        }
                    }
                }
            }
            
            continuation.onTermination = { _ in
                task.cancel()
            }
        }
    }
    
    private func processMessage(_ message: URLSessionWebSocketTask.Message) async -> [Tick]? {
        do {
            switch(message) {
            case .data:
                throw FinnhubWebSocketServiceError.unknownMessageType
            case .string(let responseString):
                guard let data = responseString.data(using: .utf8) else {
                    throw FinnhubWebSocketServiceError.decodeFailure
                }
                    
                let response = try JSONDecoder().decode(FinnhubTradeResponse.self, from: data)
                if response.type == "ping" {
                    return nil
                }

                guard let tradeData = response.data else {
                    throw FinnhubWebSocketServiceError.unknownMessageType
                }

                let ticks = tradeData.map {
                    Tick(
                        price: $0.p,
                        timestamp: $0.t,
                        symbol: $0.s,
                        volume: $0.v
                    )
                }
                return ticks
            @unknown default:
                throw FinnhubWebSocketServiceError.unknownMessageType
            }
        } catch {
            print(error.localizedDescription)
            return nil
        }
    }
    
    func close() {
        self.websocketTask?.cancel(with: .normalClosure, reason: nil)
        self.socketStatus = .disconnected
    }
}

extension FinnhubWebSocketService: URLSessionWebSocketDelegate {
    func urlSession(_ session: URLSession, webSocketTask: URLSessionWebSocketTask, didOpenWithProtocol protocol: String?) {
        print("WebSocket connection opened")
        self.socketStatus = .connected
        self.statusContinuation?.yield(self.socketStatus)
    }
    
    func urlSession(_ session: URLSession, webSocketTask: URLSessionWebSocketTask, didCloseWith closeCode: URLSessionWebSocketTask.CloseCode, reason: Data?) {
        print("WebSocket connection closed: \(closeCode.rawValue)")
        self.socketStatus = .disconnected
        self.statusContinuation?.yield(self.socketStatus)
    }
    
    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        if let error = error {
            print("WebSocket task complete with error: \(error)")
            self.socketStatus = .error
            self.statusContinuation?.yield(self.socketStatus)
        }
    }
}
