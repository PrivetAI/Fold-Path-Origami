import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var store: FoldStore
    @State private var showPrivacy = false
    @State private var showResetConfirm = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                SectionHeading(text: "Experience")
                    .padding(.top, 4)

                WashiCard(padding: 6) {
                    VStack(spacing: 0) {
                        toggleRow(title: "Sound Effects",
                                  subtitle: "Soft clicks while you fold",
                                  isOn: Binding(get: { store.save.soundOn },
                                                set: { store.save.soundOn = $0 }))
                        divider
                        toggleRow(title: "Haptics",
                                  subtitle: "Gentle taps on each action",
                                  isOn: Binding(get: { store.save.hapticsOn },
                                                set: { store.save.hapticsOn = $0 }))
                        divider
                        toggleRow(title: "Left-Handed Mirror Mode",
                                  subtitle: "Mirrors every diagram horizontally",
                                  isOn: Binding(get: { store.save.mirrorMode },
                                                set: { store.save.mirrorMode = $0 }))
                    }
                }

                SectionHeading(text: "About")

                WashiCard(padding: 6) {
                    Button(action: { showPrivacy = true }) {
                        HStack(spacing: 12) {
                            CraftIcon(shape: PrivacyShieldShape(), size: 22,
                                      color: Washi.indigo, lineWidth: 1.7)
                            Text("Privacy Policy")
                                .font(.washiSerif(15))
                                .foregroundColor(Washi.ink)
                            Spacer()
                            CraftIcon(shape: ChevronShape(pointingLeft: false), size: 13,
                                      color: Washi.inkFaint.opacity(0.6), lineWidth: 2)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 12)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(PlainButtonStyle())
                }

                SectionHeading(text: "Danger Zone")

                WashiCard(padding: 6) {
                    Button(action: { showResetConfirm = true }) {
                        HStack(spacing: 12) {
                            CraftIcon(shape: ResetLoopShape(), size: 22,
                                      color: Washi.terracotta, lineWidth: 1.8)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Reset All Progress")
                                    .font(.washiSerif(15))
                                    .foregroundColor(Washi.terracotta)
                                Text("Clears folds, favorites and achievements")
                                    .font(.washiSerif(11))
                                    .foregroundColor(Washi.inkFaint)
                            }
                            Spacer()
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 12)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(PlainButtonStyle())
                }

                Spacer(minLength: 30)
            }
            .padding(.horizontal, 16)
        }
        .background(PaperBackground())
        .navigationBarTitleDisplayMode(.inline)
        .navigationTitle(Text("Settings"))
        // Single sheet on this view (iOS 15 honors only the last .sheet).
        .sheet(isPresented: $showPrivacy) {
            FoldPrivacySheet(urlString: "https://foldpathorigami.org/privacy-policy",
                             isPresented: $showPrivacy)
        }
        .alert(isPresented: $showResetConfirm) {
            Alert(
                title: Text("Reset all progress?"),
                message: Text("Your folded models, favorites, statistics and achievements will be cleared. This cannot be undone."),
                primaryButton: .destructive(Text("Reset")) {
                    store.resetProgress()
                },
                secondaryButton: .cancel()
            )
        }
    }

    private var divider: some View {
        Rectangle()
            .fill(Washi.grain.opacity(0.25))
            .frame(height: 1)
            .padding(.horizontal, 10)
    }

    private func toggleRow(title: String, subtitle: String, isOn: Binding<Bool>) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.washiSerif(15))
                    .foregroundColor(Washi.ink)
                Text(subtitle)
                    .font(.washiSerif(11))
                    .foregroundColor(Washi.inkFaint)
            }
            Spacer()
            // Custom paper toggle (no system Toggle styling)
            Button(action: {
                isOn.wrappedValue.toggle()
                store.lightHaptic()
            }) {
                ZStack(alignment: isOn.wrappedValue ? .trailing : .leading) {
                    Capsule()
                        .fill(isOn.wrappedValue ? Washi.moss : Washi.grain.opacity(0.5))
                        .frame(width: 50, height: 29)
                    Circle()
                        .fill(Washi.card)
                        .frame(width: 23, height: 23)
                        .padding(3)
                        .shadow(color: Washi.ink.opacity(0.2), radius: 1.5, x: 0, y: 1)
                }
                .animation(.easeOut(duration: 0.15), value: isOn.wrappedValue)
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 10)
    }
}

// Privacy Policy sheet with a dismiss header — the fullscreen web view swallows
// the swipe-to-dismiss gesture, so an explicit Close button is required.
private struct FoldPrivacySheet: View {
    let urlString: String
    @Binding var isPresented: Bool

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Privacy Policy")
                    .font(.washiSerif(16))
                    .foregroundColor(Washi.ink)
                Spacer()
                Button(action: { isPresented = false }) {
                    Text("Close")
                        .font(.washiSerif(15))
                        .foregroundColor(Washi.indigo)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 7)
                        .contentShape(Rectangle())
                }
                .buttonStyle(PlainButtonStyle())
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Washi.cream)

            Rectangle()
                .fill(Washi.grain.opacity(0.3))
                .frame(height: 1)

            FoldPathWebPanel(urlString: urlString)
                .edgesIgnoringSafeArea(.bottom)
                .background(Color.black.ignoresSafeArea())
        }
        .background(Washi.cream.ignoresSafeArea())
    }
}
