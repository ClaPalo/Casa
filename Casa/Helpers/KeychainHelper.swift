//
//  KeychainHelper.swift
//  Casa
//
//  Created by Claudio Paloscia on 22/6/26.
//

import Foundation

struct KeychainHelper {
    private static let service: String = "com.claudiopaloscia.casa.credentials"
    
    static func save (_ value: String, for key: String) {
        guard let data = value.data(using: .utf8) else { return }
        
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
            kSecValueData as String: data
        ]
        
        SecItemDelete(query as CFDictionary)
        
        let status = SecItemAdd(query as CFDictionary, nil)
        
        if status != errSecSuccess {
            print("Error saving keychain item: \(status)")
        }
    }
    
    static func read (for key: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
            kSecReturnData as String: kCFBooleanTrue!,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        guard status != errSecItemNotFound else {print("No item found"); return nil} //TODO: Define an error here and throw it
        if status != errSecSuccess {
            print("Error reading keychain item: \(status)")
            return nil //TODO: Same here
        }
        
        guard let data = item as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }
    
    static func delete (for key: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key
        ]
        
        let status = SecItemDelete(query as CFDictionary)
        if status != errSecSuccess {
            print("Error deleting keychain item: \(status)")
        }
    }
}
