//
//  CacheService.swift
//  StockChart
//
//  Created by jake on 11/18/26.
//

import Foundation

actor CacheService<CacheValue> {
    struct CacheEntry {
        let storedAt: Date
        let value: CacheValue
    }

    private var cache: [AnyHashable:CacheEntry] = [:]
    
    func get(_ key: AnyHashable) -> CacheValue? {
        if let cached = cache[key] {
            return cached.value
        }
        return nil
    }
    
    func put(key: AnyHashable, value: CacheValue) {
        cache[key] = CacheEntry(storedAt: Date(), value: value)
    }
}
