// Views/BookingConfigView.swift

import SwiftUI

struct BookingConfigView: View {

    @EnvironmentObject var vm: AppViewModel

    var body: some View {
        Form {
            // MARK: Park & Attraction
            Section("Target") {
                Picker("Park", selection: $vm.selectedPark) {
                    ForEach(Park.allCases) { park in
                        Text(park.displayName).tag(park)
                    }
                }
                .onChange(of: vm.selectedPark) {
                    vm.selectedAttraction = nil
                }

                Picker("Attraction", selection: $vm.selectedAttraction) {
                    Text("Select…").tag(Optional<Attraction>.none)
                    ForEach(vm.availableAttractions) { attraction in
                        Text(attraction.name).tag(Optional(attraction))
                    }
                }
            }

            // MARK: Date
            Section("Date") {
                DatePicker(
                    "Reservation Date",
                    selection: $vm.targetDate,
                    in: Date()...,
                    displayedComponents: .date
                )
            }

            // MARK: Time preference
            Section {
                Toggle("Preferred time window", isOn: $vm.useTimeWindow)

                if vm.useTimeWindow {
                    DatePicker("Earliest", selection: $vm.preferredStart, displayedComponents: .hourAndMinute)
                    DatePicker("Latest",   selection: $vm.preferredEnd,   displayedComponents: .hourAndMinute)
                }
            } header: {
                Text("Time Preference")
            } footer: {
                Text("If off, any available slot will be booked.")
            }

            // MARK: Poll interval
            Section {
                HStack {
                    Text("Check every")
                    Spacer()
                    Stepper(
                        "\(Int(vm.intervalSeconds))s",
                        value: $vm.intervalSeconds,
                        in: 5...60,
                        step: 5
                    )
                }
            } header: {
                Text("Polling Interval")
            } footer: {
                Text("Lower = faster response but higher request rate.")
            }

            // MARK: Party
            Section("Party Members") {
                if vm.isLoadingParty {
                    ProgressView("Loading party…")
                } else if let err = vm.partyError {
                    Label(err, systemImage: "xmark.circle")
                        .foregroundStyle(.red)
                        .font(.footnote)
                } else if vm.partyMembers.isEmpty {
                    Text("No party members loaded.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach($vm.partyMembers) { $member in
                        Toggle(member.name, isOn: $member.isSelected)
                    }
                }
            }
        }
        .navigationTitle("Configure")
    }
}
