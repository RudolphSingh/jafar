// Network/DisneyAPIClient.swift
//
// Base HTTP client. Attaches auth tokens, handles 401 refresh, and decodes JSON.

import Foundation

enum APIError: LocalizedError {
    case notAuthenticated
    case httpError(Int, String?)
    case decodingError(Error)
    case networkError(Error)

    var errorDescription: String? {
        switch self {
        case .notAuthenticated:        return "Not authenticated. Please log in."
        case .httpError(let code, let msg): return "HTTP \(code): \(msg ?? "Unknown error")"
        case .decodingError(let e):    return "Decoding failed: \(e.localizedDescription)"
        case .networkError(let e):     return "Network error: \(e.localizedDescription)"
        }
    }
}

final class DisneyAPIClient {

    static let shared = DisneyAPIClient()
    private let session = URLSession.shared
    private let auth = DisneyAuthManager.shared

    private init() {}

    // MARK: - Core request

    func get<T: Decodable>(_ url: URL, as type: T.Type) async throws -> T {
        let data = try await perform(request: makeRequest(url: url, method: "GET"))
        return try decode(data, as: type)
    }

    func post<Body: Encodable, Response: Decodable>(
        _ url: URL,
        body: Body,
        as type: Response.Type
    ) async throws -> Response {
        var request = makeRequest(url: url, method: "POST")
        request.httpBody = try JSONEncoder().encode(body)
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let data = try await perform(request: request)
        return try decode(data, as: type)
    }

    // MARK: - Internals

    private func makeRequest(url: URL, method: String) -> URLRequest {
        var request = URLRequest(url: url)
        request.httpMethod = method
        auth.applyCommonHeaders(to: &request)

        if let token = auth.accessToken {
            request.setValue("BEARER \(token)", forHTTPHeaderField: "Authorization")
        }
        return request
    }

    private func perform(request: URLRequest) async throws -> Data {
        guard auth.isAuthenticated else { throw APIError.notAuthenticated }

        // Proactively refresh if token is about to expire.
        try await auth.refreshTokenIfNeeded()

        do {
            let (data, response) = try await session.data(for: request)
            guard let http = response as? HTTPURLResponse else {
                throw APIError.networkError(URLError(.badServerResponse))
            }

            if http.statusCode == 401 {
                // Token rejected — attempt one refresh then retry.
                try await auth.refreshTokenIfNeeded()
                var retried = request
                if let token = auth.accessToken {
                    retried.setValue("BEARER \(token)", forHTTPHeaderField: "Authorization")
                }
                let (retryData, retryResponse) = try await session.data(for: retried)
                guard let retryHTTP = retryResponse as? HTTPURLResponse,
                      (200...299).contains(retryHTTP.statusCode) else {
                    throw APIError.httpError(401, "Session expired")
                }
                return retryData
            }

            guard (200...299).contains(http.statusCode) else {
                let body = String(data: data, encoding: .utf8)
                throw APIError.httpError(http.statusCode, body)
            }
            return data

        } catch let error as APIError {
            throw error
        } catch {
            throw APIError.networkError(error)
        }
    }

    private func decode<T: Decodable>(_ data: Data, as type: T.Type) throws -> T {
        let decoder = JSONDecoder()
        // Disney uses ISO8601 timestamps — adjust if your proxy shows a different format.
        decoder.dateDecodingStrategy = .iso8601
        do {
            return try decoder.decode(type, from: data)
        } catch {
            throw APIError.decodingError(error)
        }
    }
}
