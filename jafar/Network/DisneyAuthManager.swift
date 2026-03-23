// Network/DisneyAuthManager.swift
//
// Handles Disney login and session token management.
//
// SETUP REQUIRED:
//   1. Use Charles Proxy / Proxyman to capture your MDE app traffic.
//   2. Log into the MDE app and note:
//      - The login endpoint URL
//      - Request headers (User-Agent, x-disney-internal-site, etc.)
//      - The token field name in the response JSON
//   3. Fill in the TODOs below with what you capture.

import Foundation

enum AuthError: LocalizedError {
    case invalidCredentials
    case networkError(Error)
    case tokenMissing
    case sessionExpired

    var errorDescription: String? {
        switch self {
        case .invalidCredentials: return "Invalid Disney ID or password."
        case .networkError(let e): return "Network error: \(e.localizedDescription)"
        case .tokenMissing: return "No auth token in response."
        case .sessionExpired: return "Session expired. Please log in again."
        }
    }
}

@MainActor
final class DisneyAuthManager: ObservableObject {

    static let shared = DisneyAuthManager()

    @Published var isAuthenticated = false
    @Published var accessToken: String? = nil

    // Keychain keys
    private let tokenKey   = "disney_access_token"
    private let refreshKey = "disney_refresh_token"
    private let expiryKey  = "disney_token_expiry"

    private init() {
        loadStoredToken()
    }

    // MARK: - Login

    func login(username: String, password: String) async throws {
        // TODO: Replace with the actual Disney login endpoint captured from proxy.
        // Example observed endpoint (verify against your proxy capture):
        //   POST https://disneyid.disney.go.com/api/v1/id/login
        //
        // TODO: Verify exact field names from proxy capture.
        let endpoint = URL(string: "https://disneyid.disney.go.com/api/v1/id/login")!

        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        applyCommonHeaders(to: &request)

        // TODO: Confirm exact body keys from captured request.
        let body: [String: String] = [
            "loginValue": username,
            "password": password
        ]
        request.httpBody = try JSONEncoder().encode(body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let http = response as? HTTPURLResponse else {
            throw AuthError.networkError(URLError(.badServerResponse))
        }

        if http.statusCode == 401 { throw AuthError.invalidCredentials }

        // TODO: Update the JSON key names below to match what you see in the proxy.
        struct LoginResponse: Decodable {
            let access_token: String?   // TODO: verify key name
            let refresh_token: String?  // TODO: verify key name
            let expires_in: Int?        // TODO: verify key name
        }

        let decoded = try JSONDecoder().decode(LoginResponse.self, from: data)
        guard let token = decoded.access_token else { throw AuthError.tokenMissing }

        saveToken(
            access: token,
            refresh: decoded.refresh_token,
            expiresIn: decoded.expires_in ?? 3600
        )
        accessToken = token
        isAuthenticated = true
    }

    // MARK: - Token refresh

    func refreshTokenIfNeeded() async throws {
        guard let expiry = loadExpiry(), expiry < Date() else { return }

        guard let refreshToken = KeychainHelper.load(key: refreshKey) else {
            throw AuthError.sessionExpired
        }

        // TODO: Replace with actual refresh endpoint from proxy capture.
        let endpoint = URL(string: "https://disneyid.disney.go.com/api/v1/id/refresh")!
        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        applyCommonHeaders(to: &request)

        let body = ["refresh_token": refreshToken]   // TODO: verify key name
        request.httpBody = try JSONEncoder().encode(body)

        let (data, _) = try await URLSession.shared.data(for: request)

        struct RefreshResponse: Decodable {
            let access_token: String?  // TODO: verify key name
            let expires_in: Int?       // TODO: verify key name
        }

        let decoded = try JSONDecoder().decode(RefreshResponse.self, from: data)
        guard let newToken = decoded.access_token else { throw AuthError.tokenMissing }

        saveToken(access: newToken, refresh: refreshToken, expiresIn: decoded.expires_in ?? 3600)
        accessToken = newToken
    }

    func logout() {
        KeychainHelper.delete(key: tokenKey)
        KeychainHelper.delete(key: refreshKey)
        UserDefaults.standard.removeObject(forKey: expiryKey)
        accessToken = nil
        isAuthenticated = false
    }

    // MARK: - Common headers

    /// Apply headers that Disney's API expects on every request.
    /// TODO: Capture the exact headers from your proxy and fill them in here.
    func applyCommonHeaders(to request: inout URLRequest) {
        // TODO: Replace these with exact values from proxy capture.
        request.setValue("DisneyWorld/7.0 (iPhone; iOS 17.0)", forHTTPHeaderField: "User-Agent")
        request.setValue("wdw", forHTTPHeaderField: "x-disney-internal-site")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
    }

    // MARK: - Persistence

    private func saveToken(access: String, refresh: String?, expiresIn: Int) {
        KeychainHelper.save(key: tokenKey, value: access)
        if let refresh { KeychainHelper.save(key: refreshKey, value: refresh) }
        let expiry = Date().addingTimeInterval(TimeInterval(expiresIn - 60))
        UserDefaults.standard.set(expiry, forKey: expiryKey)
    }

    private func loadStoredToken() {
        if let token = KeychainHelper.load(key: tokenKey),
           let expiry = loadExpiry(), expiry > Date() {
            accessToken = token
            isAuthenticated = true
        }
    }

    private func loadExpiry() -> Date? {
        UserDefaults.standard.object(forKey: expiryKey) as? Date
    }
}

// MARK: - Minimal Keychain helper

enum KeychainHelper {
    static func save(key: String, value: String) {
        let data = Data(value.utf8)
        let query: [CFString: Any] = [
            kSecClass: kSecClassGenericPassword,
            kSecAttrAccount: key,
            kSecValueData: data
        ]
        SecItemDelete(query as CFDictionary)
        SecItemAdd(query as CFDictionary, nil)
    }

    static func load(key: String) -> String? {
        let query: [CFString: Any] = [
            kSecClass: kSecClassGenericPassword,
            kSecAttrAccount: key,
            kSecReturnData: true,
            kSecMatchLimit: kSecMatchLimitOne
        ]
        var result: AnyObject?
        SecItemCopyMatching(query as CFDictionary, &result)
        guard let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    static func delete(key: String) {
        let query: [CFString: Any] = [
            kSecClass: kSecClassGenericPassword,
            kSecAttrAccount: key
        ]
        SecItemDelete(query as CFDictionary)
    }
}
