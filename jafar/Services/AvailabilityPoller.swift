// Services/AvailabilityPoller.swift
//
// Repeatedly checks LL availability for a target attraction and books
// the first slot that falls within the user's preferred time window.

import Foundation

enum PollerState {
    case idle
    case polling
    case booked(BookingResult)
    case failed(String)
}

@MainActor
final class AvailabilityPoller: ObservableObject {

    static let shared = AvailabilityPoller()

    @Published var state: PollerState = .idle
    @Published var checkCount: Int = 0
    @Published var lastChecked: Date? = nil
    @Published var lastError: String? = nil

    // Configuration set by the user before starting
    var targetAttraction: Attraction?
    var targetDate: Date = Date()
    var preferredStartTime: Date? = nil     // nil = any time
    var preferredEndTime: Date? = nil
    var partyMemberIds: [String] = []
    var intervalSeconds: Double = 10.0      // how often to poll

    private var task: Task<Void, Never>? = nil
    private let service = LightningLaneService.shared

    private init() {}

    // MARK: - Control

    func start() {
        guard task == nil else { return }
        guard targetAttraction != nil else {
            state = .failed("No attraction selected.")
            return
        }
        state = .polling
        checkCount = 0
        task = Task { await pollLoop() }
    }

    func stop() {
        task?.cancel()
        task = nil
        if case .polling = state { state = .idle }
    }

    // MARK: - Poll loop

    private func pollLoop() async {
        while !Task.isCancelled {
            await checkAndBook()

            if case .booked = state { break }
            if case .failed = state { break }

            try? await Task.sleep(nanoseconds: UInt64(intervalSeconds * 1_000_000_000))
        }
        task = nil
    }

    private func checkAndBook() async {
        guard let attraction = targetAttraction else { return }

        do {
            let availability = try await service.fetchAvailability(
                attraction: attraction,
                date: targetDate
            )

            checkCount += 1
            lastChecked = Date()
            lastError = nil

            // Find the best slot matching the time preference
            guard let slot = bestSlot(from: availability.slots) else { return }

            // Slot found — attempt booking
            let result = try await service.book(
                attraction: attraction,
                slot: slot,
                partyMemberIds: partyMemberIds
            )

            if result.success {
                state = .booked(result)
                stop()
            } else {
                // Slot was grabbed by someone else — keep polling
                lastError = result.errorMessage ?? "Slot no longer available, retrying…"
            }

        } catch {
            lastError = error.localizedDescription
            // Keep polling on transient errors; stop on auth errors
            if let apiError = error as? APIError, case .notAuthenticated = apiError {
                state = .failed("Authentication required. Please log in again.")
                stop()
            }
        }
    }

    // MARK: - Slot selection

    private func bestSlot(from slots: [LLTimeSlot]) -> LLTimeSlot? {
        let available = slots.filter { $0.available }

        if let start = preferredStartTime, let end = preferredEndTime {
            // Prefer a slot whose start time falls in the user's window
            return available.first { slot in
                slot.startTime >= start && slot.startTime <= end
            } ?? available.first  // fall back to any available slot
        }

        return available.first
    }
}
