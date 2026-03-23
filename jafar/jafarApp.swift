//
//  jafarApp.swift
//  jafar
//
//  Created by Rudolph Singh on 3/8/26.
//

import SwiftUI

@main
struct jafarApp: App {

    @StateObject private var vm = AppViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(vm)
        }
    }
}
