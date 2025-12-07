import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var mealPlanStore: MealPlanStore
    @AppStorage("apiKey") private var apiKey: String = ""
    @State private var showingAPIKeyInput = false
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("API Configuration")) {
                    HStack {
                        Text("OpenAI API Key")
                        Spacer()
                        if apiKey.isEmpty {
                            Text("Not set")
                                .foregroundColor(.red)
                        } else {
                            Text("Configured")
                                .foregroundColor(.green)
                        }
                    }
                    
                    Button(action: { showingAPIKeyInput = true }) {
                        Text(apiKey.isEmpty ? "Set API Key" : "Update API Key")
                    }
                }
                
                Section(header: Text("About")) {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }
                    
                    Link("Privacy Policy", destination: URL(string: "https://example.com/privacy")!)
                    Link("Terms of Service", destination: URL(string: "https://example.com/terms")!)
                }
                
                Section(header: Text("Data")) {
                    Button(role: .destructive, action: clearAllData) {
                        Text("Clear All Data")
                    }
                }
            }
            .navigationTitle("Settings")
            .sheet(isPresented: $showingAPIKeyInput) {
                APIKeyInputView(apiKey: $apiKey)
            }
        }
    }
    
    private func clearAllData() {
        mealPlanStore.currentMealPlan = nil
    }
}

struct APIKeyInputView: View {
    @Binding var apiKey: String
    @Environment(\.dismiss) var dismiss
    @State private var inputKey: String = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("OpenAI API Key"), footer: Text("Your API key is stored securely on your device and never shared.")) {
                    SecureField("Enter API Key", text: $inputKey)
                        .textContentType(.password)
                }
            }
            .navigationTitle("API Key")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        apiKey = inputKey
                        dismiss()
                    }
                    .disabled(inputKey.isEmpty)
                }
            }
            .onAppear {
                inputKey = apiKey
            }
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(MealPlanStore())
}

