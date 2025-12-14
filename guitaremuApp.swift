import SwiftUI
import UniformTypeIdentifiers

@main
struct GuitarRigApp: App {
    @StateObject private var viewModel = AppViewModel()
    @State private var showAlert = false
    @State private var alertMessage = ""

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(viewModel)
                .frame(minWidth: 1200, minHeight: 900)
                .alert(isPresented: $showAlert) {
                    Alert(title: Text("Preset Error"),
                          message: Text(alertMessage),
                          dismissButton: .default(Text("OK")))
                }
        }
        .commands {
            CommandGroup(replacing: .newItem) { }
            CommandGroup(after: .importExport) {
                Button("Import Preset…") { openPresetFile() }
                    .keyboardShortcut("o", modifiers: [.command])
                Button("Save Preset…") { saveCurrentPreset() }
                    .keyboardShortcut("s", modifiers: [.command])
            }
        }
    }

    private func openPresetFile() {
        let panel = NSOpenPanel()
        if let type = UTType(filenameExtension: "fahq") {
            panel.allowedContentTypes = [type]
        }
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false

        if panel.runModal() == .OK, let url = panel.url {
            viewModel.importPreset(from: url)
        }
    }

    private func saveCurrentPreset() {
        guard let preset = viewModel.currentPreset else {
            alertMessage = "No preset selected to save"
            showAlert = true
            return
        }

        let panel = NSSavePanel()
        if let type = UTType(filenameExtension: "fahq") {
            panel.allowedContentTypes = [type]
        }
        panel.nameFieldStringValue = "\(preset.artist)-\(preset.name).fahq"

        if panel.runModal() == .OK, let url = panel.url {
            viewModel.savePreset(to: url)
        }
    }
}
