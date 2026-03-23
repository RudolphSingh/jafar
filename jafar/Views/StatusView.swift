// Views/StatusView.swift
//
// Shows live poller status and the booking result.

import SwiftUI

struct StatusView: View {

    @EnvironmentObject var vm: AppViewModel
    @ObservedObject var poller = AvailabilityPoller.shared

    var body: some View {
        VStack(spacing: 24) {

            // Attraction summary
            if let attraction = vm.selectedAttraction {
                VStack(spacing: 4) {
                    Text(attraction.name)
                        .font(.title2).fontWeight(.semibold)
                    Text(vm.selectedPark.displayName)
                        .font(.subheadline).foregroundStyle(.secondary)
                    Text(vm.targetDate, style: .date)
                        .font(.subheadline).foregroundStyle(.secondary)
                }
            }

            Divider()

            // State display
            switch poller.state {
            case .idle:
                Label("Ready", systemImage: "clock")
                    .foregroundStyle(.secondary)

            case .polling:
                VStack(spacing: 12) {
                    ProgressView()
                        .scaleEffect(1.4)
                    Text("Checking availability…")
                        .font(.headline)
                    Text("Check #\(poller.checkCount)")
                        .foregroundStyle(.secondary)
                    if let last = poller.lastChecked {
                        Text("Last checked \(last, style: .relative) ago")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    if let err = poller.lastError {
                        Text(err)
                            .font(.footnote)
                            .foregroundStyle(.orange)
                            .multilineTextAlignment(.center)
                    }
                }

            case .booked(let result):
                VStack(spacing: 12) {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 56))
                        .foregroundStyle(.green)
                    Text("Booked!")
                        .font(.title).fontWeight(.bold)
                    if let conf = result.confirmationNumber {
                        Text("Confirmation: \(conf)")
                            .font(.subheadline)
                    }
                    if let start = result.returnStartTime, let end = result.returnEndTime {
                        Text("Return: \(start, style: .time) – \(end, style: .time)")
                    }
                }

            case .failed(let msg):
                VStack(spacing: 12) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 48))
                        .foregroundStyle(.red)
                    Text("Failed")
                        .font(.title2).fontWeight(.semibold)
                    Text(msg)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
            }

            Spacer()

            // Action button
            switch poller.state {
            case .idle, .failed:
                Button(action: vm.startPolling) {
                    Label("Start Monitoring", systemImage: "play.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .disabled(vm.selectedAttraction == nil)

            case .polling:
                Button(role: .destructive, action: vm.stopPolling) {
                    Label("Stop", systemImage: "stop.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)

            case .booked:
                Button(action: {
                    poller.state = .idle
                }) {
                    Label("Book Another", systemImage: "arrow.counterclockwise")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }
        }
        .padding()
        .navigationTitle("Status")
    }
}
