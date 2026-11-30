import SwiftUI
import UIKit

/// Sound, haptics, snow density, reset, and support.
struct SettingsScreen: View {
    @ObservedObject var session: YardSession
    @State private var confirmReset = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Cabinet.pad) {
                if let recovery = session.recovery {
                    RecoveryBanner(message: recovery) {
                        Task { await session.retryLoad() }
                    }
                }
                VStack(alignment: .leading, spacing: Cabinet.unit) {
                    Toggle(isOn: Binding(get: { session.creak }, set: { session.setCreak($0) })) {
                        Text("Creak")
                            .font(GeorgiaType.body())
                            .foregroundStyle(DesignTokens.ink)
                    }
                    .tint(DesignTokens.accent)
                    .frame(minHeight: Cabinet.hit)
                    Toggle(isOn: Binding(get: { session.haptics }, set: { session.setHaptics($0) })) {
                        Text("Haptics")
                            .font(GeorgiaType.body())
                            .foregroundStyle(DesignTokens.ink)
                    }
                    .tint(DesignTokens.accent)
                    .frame(minHeight: Cabinet.hit)
                }
                .padding(Cabinet.pad)
                .modifier(CabinetPlate())
                .modifier(StaggerIn(index: 0))

                VStack(alignment: .leading, spacing: Cabinet.unit) {
                    InkText(text: "Snow density", font: GeorgiaType.headline())
                    Picker("Snow density", selection: Binding(get: { session.flakes }, set: { session.setFlakes($0) })) {
                        Text("Light").tag(0)
                        Text("Steady").tag(1)
                        Text("Heavy").tag(2)
                    }
                    .pickerStyle(.segmented)
                    .font(GeorgiaType.callout())
                    .frame(minHeight: Cabinet.hit)
                }
                .padding(Cabinet.pad)
                .modifier(CabinetPlate())
                .modifier(StaggerIn(index: 1))

                VStack(alignment: .leading, spacing: Cabinet.unit) {
                    InkText(text: "Support", font: GeorgiaType.headline())
                    Button {
                        if let url = URL(string: "https://powderyard.pro/contact-us") {
                            UIApplication.shared.open(url)
                        }
                    } label: {
                        Label("Contact support", systemImage: "link")
                    }
                    .buttonStyle(CabinetButtonStyle(kind: .primary))
                    Link("Privacy policy", destination: URL(string: "https://powderyard.pro/privacy-policy/")!)
                        .font(GeorgiaType.body())
                    InkText(
                        text: "Opens the support page in your browser.",
                        font: GeorgiaType.caption(),
                        color: DesignTokens.muted
                    )
                }
                .padding(Cabinet.pad)
                .modifier(CabinetPlate())
                .modifier(StaggerIn(index: 2))

                Button("Delete saved runs") {
                    confirmReset = true
                }
                .buttonStyle(CabinetButtonStyle(kind: .destructive))
                .modifier(StaggerIn(index: 3))
                .confirmationDialog(
                    "Delete every saved run?",
                    isPresented: $confirmReset,
                    titleVisibility: .visible
                ) {
                    Button("Delete saved runs", role: .destructive) {
                        Task { await session.resetAll() }
                    }
                    Button("Cancel", role: .cancel) {}
                } message: {
                    Text("The depth history leaves this device.")
                        .font(GeorgiaType.body())
                }
            }
            .padding(Cabinet.outer)
            .padding(.bottom, Cabinet.block)
        }
        .background(DesignTokens.bg.ignoresSafeArea())
        .navigationTitle("Controls")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(DesignTokens.bg, for: .navigationBar)
    }
}
