// Network/LightningLaneService.swift
//
// All Lightning Lane API calls live here.
//
// SETUP REQUIRED — capture these with a proxy tool (Charles/Proxyman):
//   1. Open MDE app → tap a ride → tap "Lightning Lane" → see availability
//      Capture: GET request URL, query params, response JSON shape
//   2. Tap "Select" on a time slot to book
//      Capture: POST request URL, request body JSON, response JSON shape
//   3. Fill in the TODOs below.

import Foundation

final class LightningLaneService {

    static let shared = LightningLaneService()
    private let client = DisneyAPIClient.shared
    private init() {}

    // MARK: - Base URL
    //
    // TODO: Replace with the base URL captured from your proxy.
    // Commonly observed prefix (verify against your capture):
    private let baseURL = "https://disneyworld.disney.go.com"

    // MARK: - Fetch availability for one attraction

    /// Returns available LL time slots for the given attraction on the given date.
    func fetchAvailability(
        attraction: Attraction,
        date: Date
    ) async throws -> LLAvailabilityResponse {

        // TODO: Replace with the exact path you see in the proxy.
        // Example pattern (verify!):
        //   GET /passes/api/v1/experiences/{attractionId}/availability?date=YYYY-MM-DD&parkId={parkId}
        let dateStr = ISO8601DateFormatter.yyyyMMdd.string(from: date)
        let path = "/passes/api/v1/experiences/\(attraction.id)/availability"

        var components = URLComponents(string: baseURL + path)!
        components.queryItems = [
            // TODO: Confirm param names from proxy capture.
            URLQueryItem(name: "date",   value: dateStr),
            URLQueryItem(name: "parkId", value: attraction.parkId),
        ]

        guard let url = components.url else {
            throw APIError.networkError(URLError(.badURL))
        }

        return try await client.get(url, as: LLAvailabilityResponse.self)
    }

    // MARK: - Book a Lightning Lane slot

    /// Attempts to book the given time slot for the given attraction.
    /// Returns a BookingResult indicating success/failure and confirmation details.
    func book(
        attraction: Attraction,
        slot: LLTimeSlot,
        partyMemberIds: [String]
    ) async throws -> BookingResult {

        // TODO: Replace with the exact booking endpoint from proxy capture.
        // Example pattern (verify!):
        //   POST /passes/api/v1/experiences/{attractionId}/book
        let path = "/passes/api/v1/experiences/\(attraction.id)/book"
        let url = URL(string: baseURL + path)!

        // TODO: Update body keys to match what the proxy shows in the actual booking request.
        struct BookingRequest: Encodable {
            let slotId: String
            let partyIds: [String]
            let parkId: String
        }

        let body = BookingRequest(
            slotId: slot.id,
            partyIds: partyMemberIds,
            parkId: attraction.parkId
        )

        return try await client.post(url, body: body, as: BookingResult.self)
    }

    // MARK: - Fetch current party members (needed for booking)

    /// Returns the Disney account IDs for the logged-in user's party.
    func fetchPartyMembers() async throws -> [PartyMember] {
        // TODO: Replace with the actual endpoint from proxy capture.
        let url = URL(string: baseURL + "/api/v1/profile/me/family")!
        return try await client.get(url, as: [PartyMember].self)
    }
}

// MARK: - Supporting types

struct PartyMember: Identifiable, Codable {
    let id: String
    let name: String
    var isSelected: Bool = true

    // TODO: Update CodingKeys to match actual API JSON field names.
    enum CodingKeys: String, CodingKey {
        case id   = "xid"     // verify
        case name = "name"    // verify
    }
}

// MARK: - Date formatter helper

extension ISO8601DateFormatter {
    static let yyyyMMdd: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withFullDate, .withDashSeparatorInDate]
        return f
    }()
}
