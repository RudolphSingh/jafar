// ViewModels/AppViewModel.swift
//
// Central app state shared across all views.

import Foundation
import SwiftUI

@MainActor
final class AppViewModel: ObservableObject {

    // Auth
    let auth = DisneyAuthManager.shared
    let poller = AvailabilityPoller.shared
    let service = LightningLaneService.shared

    // Booking config
    @Published var selectedPark: Park = .magicKingdom
    @Published var selectedAttraction: Attraction? = nil
    @Published var targetDate: Date = Date()
    @Published var useTimeWindow: Bool = false
    @Published var preferredStart: Date = Calendar.current.startOfDay(for: Date())
    @Published var preferredEnd: Date = Calendar.current.startOfDay(for: Date()).addingTimeInterval(8 * 3600)
    @Published var intervalSeconds: Double = 10
    @Published var partyMembers: [PartyMember] = []

    // UI state
    @Published var isLoadingParty: Bool = false
    @Published var partyError: String? = nil
    @Published var loginError: String? = nil
    @Published var isLoggingIn: Bool = false

    var availableAttractions: [Attraction] {
        Attraction.attractions(for: selectedPark)
    }

    var selectedPartyIds: [String] {
        partyMembers.filter { $0.isSelected }.map { $0.id }
    }

    // MARK: - Auth

    func login(username: String, password: String) async {
        isLoggingIn = true
        loginError = nil
        do {
            try await auth.login(username: username, password: password)
            await loadPartyMembers()
        } catch {
            loginError = error.localizedDescription
        }
        isLoggingIn = false
    }

    func logout() {
        poller.stop()
        auth.logout()
        partyMembers = []
    }

    // MARK: - Party

    func loadPartyMembers() async {
        isLoadingParty = true
        partyError = nil
        do {
            partyMembers = try await service.fetchPartyMembers()
        } catch {
            partyError = error.localizedDescription
        }
        isLoadingParty = false
    }

    // MARK: - Polling

    func startPolling() {
        guard let attraction = selectedAttraction else { return }

        poller.targetAttraction = attraction
        poller.targetDate = targetDate
        poller.preferredStartTime = useTimeWindow ? preferredStart : nil
        poller.preferredEndTime   = useTimeWindow ? preferredEnd   : nil
        poller.partyMemberIds     = selectedPartyIds
        poller.intervalSeconds    = intervalSeconds
        poller.start()
    }

    func stopPolling() {
        poller.stop()
    }
}
