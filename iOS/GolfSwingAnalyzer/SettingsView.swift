import SwiftUI

struct SettingsView: View {
    @AppStorage("anthropic_api_key") private var apiKey = ""
    @State private var showKey = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        Group {
                            if showKey {
                                TextField("sk-ant-...", text: $apiKey)
                                    .autocorrectionDisabled()
                                    .textInputAutocapitalization(.never)
                            } else {
                                SecureField("sk-ant-...", text: $apiKey)
                            }
                        }

                        Button {
                            showKey.toggle()
                        } label: {
                            Image(systemName: showKey ? "eye.slash" : "eye")
                                .foregroundStyle(.secondary)
                        }
                        .buttonStyle(.plain)
                    }
                } header: {
                    Text("Anthropic API Key")
                } footer: {
                    Text("Get your key at console.anthropic.com. It is stored locally on this device only.")
                }

                Section("App Info") {
                    LabeledContent("Model", value: "Claude Opus 4.8")
                    LabeledContent("Analysis", value: "Clock Method")
                    LabeledContent("Cost per analysis", value: "~$0.01–0.02")
                }

                Section("Clock Method Reference") {
                    ForEach(reference, id: \.pos) { row in
                        HStack(spacing: 12) {
                            Text(row.pos)
                                .font(.system(.callout, design: .monospaced).weight(.semibold))
                                .foregroundStyle(.green)
                                .frame(width: 48, alignment: .leading)
                            Text(row.desc)
                                .font(.callout)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Settings")
        }
    }

    private let reference = [
        (pos: "6:00",  desc: "Address"),
        (pos: "7–8",   desc: "Chip swing"),
        (pos: "9:00",  desc: "Half swing — arm parallel to ground"),
        (pos: "9:30",  desc: "Between half & three-quarter"),
        (pos: "10:00", desc: "Three-quarter swing"),
        (pos: "12:00", desc: "Full swing"),
    ]
}

#Preview {
    SettingsView()
}
