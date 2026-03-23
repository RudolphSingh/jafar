// ContentView.swift
//
// Root view — shows LoginView if not authenticated, otherwise the tab bar.

import SwiftUI

struct ContentView: View {

    @EnvironmentObject var vm: AppViewModel

    var body: some View {
        if !vm.auth.isAuthenticated {
            LoginView()
        } else {
            TabView {
                NavigationStack {
                    BookingConfigView()
                }
                .tabItem {
                    Label("Configure", systemImage: "slider.horizontal.3")
                }

                NavigationStack {
                    StatusView()
                }
                .tabItem {
                    Label("Status", systemImage: "bolt.fill")
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Sign Out", role: .destructive) {
                        vm.logout()
                    }
                    .font(.footnote)
                }
            }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(AppViewModel())
}
