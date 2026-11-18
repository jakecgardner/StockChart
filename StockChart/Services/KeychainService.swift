//
//  KeyChainService.swift
//  StockChart
//
//  Created by jake on 11/18/26.
//

import Foundation
import Security

enum KeychainError: LocalizedError {
    case duplicateItem
    case unknown(OSStatus)
    case noItem
    case invalidData
    case unexpectedStatus(OSStatus)

    var localizedDescription: String {
        switch self {
        case .duplicateItem: return "An item with the same service and account already exists."
        case .noItem: return "No item found in the Keychain."
        case .invalidData: return "Invalid data format."
        case .unknown(let status): return "Unknown Keychain error: \(status)"
        case .unexpectedStatus(let status): return "Unexpected Keychain status: \(status)"
        }
    }
}

final class KeychainService {
    private static let serviceIdentifier = Bundle.main.bundleIdentifier ?? "com.app.bundleId"
    
    static func save(key: String, value: String) throws {
        guard let data = value.data(using: .utf8) else {
            throw KeychainError.invalidData
        }

        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: serviceIdentifier,
            kSecAttrAccount as String: key,
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        ]

        SecItemDelete(query as CFDictionary)
        let status = SecItemAdd(query as CFDictionary, nil)

        guard status == errSecSuccess else {
            if status == errSecDuplicateItem {
                throw KeychainError.duplicateItem
            } else {
                throw KeychainError.unknown(status)
            }
        }
    }
    
    static func get(key: String) throws -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: serviceIdentifier,
            kSecAttrAccount as String: key,
            kSecReturnData as String: kCFBooleanTrue!,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)

        guard status == errSecSuccess else {
            if status == errSecItemNotFound {
                return nil
            } else {
                throw KeychainError.unknown(status)
            }
        }

        guard let data = item as? Data,
              let value = String(data: data, encoding: .utf8) else {
            throw KeychainError.invalidData
        }

        return value
    }
}
