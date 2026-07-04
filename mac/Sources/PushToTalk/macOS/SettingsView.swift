import SwiftUI
import AVFoundation
import ServiceManagement

struct SettingsView: View {
    @ObservedObject private var settings = Settings.shared
    @State private var microphones: [AVCaptureDevice] = []

    var body: some View {
        Form {
            Picker("ホットキー", selection: $settings.hotkey) {
                ForEach(HotkeyOption.allCases, id: \.self) { option in
                    Text(option.displayName).tag(option)
                }
            }

            Picker("マイク", selection: $settings.microphoneUniqueID) {
                Text("システムのデフォルト").tag(String?.none)
                ForEach(microphones, id: \.uniqueID) { device in
                    Text(device.localizedName).tag(String?.some(device.uniqueID))
                }
            }

            Toggle("ログイン時に自動起動", isOn: Binding(
                get: { settings.launchAtLogin },
                set: { newValue in
                    settings.launchAtLogin = newValue
                    do {
                        if newValue {
                            try SMAppService.mainApp.register()
                        } else {
                            try SMAppService.mainApp.unregister()
                        }
                    } catch {
                        NSLog("PushToTalk: launch-at-login toggle failed: \(error)")
                    }
                }
            ))
        }
        .padding(20)
        .frame(width: 360)
        .onAppear {
            // AVCaptureDevice.devices(for:) works back to the oldest supported
            // OS; the newer DiscoverySession microphone device type requires
            // macOS 14+, which would break the Ventura (13) support target.
            microphones = AVCaptureDevice.devices(for: .audio)
        }
    }
}
