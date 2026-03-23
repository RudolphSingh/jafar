// Views/LoginView.swift

import SwiftUI

struct LoginView: View {

    @EnvironmentObject var vm: AppViewModel
    @State private var username = ""
    @State private var password = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Disney ID") {
                    TextField("Email", text: $username)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.emailAddress)
                        .autocorrectionDisabled()

                    SecureField("Password", text: $password)
                }

                Section {
                    Button {
                        Task { await vm.login(username: username, password: password) }
                    } label: {
                        HStack {
                            Spacer()
                            if vm.isLoggingIn {
                                ProgressView()
                            } else {
                                Text("Sign In")
                                    .fontWeight(.semibold)
                            }
                            Spacer()
                        }
                    }
                    .disabled(username.isEmpty || password.isEmpty || vm.isLoggingIn)
                }

                if let error = vm.loginError {
                    Section {
                        Label(error, systemImage: "xmark.circle.fill")
                            .foregroundStyle(.red)
                            .font(.footnote)
                    }
                }
            }
            .navigationTitle("Sign In")
        }
    }
}
