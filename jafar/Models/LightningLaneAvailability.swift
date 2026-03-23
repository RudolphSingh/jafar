// Models/LightningLaneAvailability.swift
//
// Fill in the exact JSON keys after capturing traffic with a proxy (Charles/Proxyman).

import Foundation

/// A single return-time window offered by Disney for a Lightning Lane.
struct LLTimeSlot: Identifiable, Codable {
    let id: String              // e.g. "2026-03-22T14:00:00"
    let startTime: Date
    let endTime: Date
    let available: Bool

    // TODO: update CodingKeys to match actual API JSON field names
    enum CodingKeys: String, CodingKey {
        case id          = "id"
        case startTime   = "startTime"
        case endTime     = "endTime"
        case available   = "available"
    }
}

/// The full availability response for one attraction.
struct LLAvailabilityResponse: Codable {
    let attractionId: String
    let slots: [LLTimeSlot]

    // TODO: update CodingKeys to match actual API JSON field names
    enum CodingKeys: String, CodingKey {
        case attractionId = "id"
        case slots        = "timeSlots"
    }
}

/// The result of a booking attempt.
struct BookingResult: Codable {
    let success: Bool
    let confirmationNumber: String?
    let returnStartTime: Date?
    let returnEndTime: Date?
    let errorMessage: String?
}
