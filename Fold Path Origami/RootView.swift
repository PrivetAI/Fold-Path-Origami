import SwiftUI

struct RootView: View {
    @StateObject private var store = FoldStore()
    @State private var selectedTab = 0
    @State private var showOnboarding = false

    var body: some View {
        ZStack {
            PaperBackground()

            VStack(spacing: 0) {
                Group {
                    switch selectedTab {
                    case 0:
                        NavigationView { FoldHomeView() }
                            .navigationViewStyle(StackNavigationViewStyle())
                    case 1:
                        NavigationView { CodexView() }
                            .navigationViewStyle(StackNavigationViewStyle())
                    case 2:
                        NavigationView { CollectionView() }
                            .navigationViewStyle(StackNavigationViewStyle())
                    default:
                        NavigationView { MoreView() }
                            .navigationViewStyle(StackNavigationViewStyle())
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                tabBar
            }

            toastOverlay
        }
        .environmentObject(store)
        .preferredColorScheme(.light)
        .onAppear {
            if !store.save.onboardingDone {
                showOnboarding = true
            }
        }
        .fullScreenCover(isPresented: $showOnboarding) {
            OnboardingView {
                store.finishOnboarding()
                showOnboarding = false
            }
        }
    }

    // MARK: Tab bar

    private var tabBar: some View {
        HStack(spacing: 0) {
            tabButton(0, "Fold",
                      AnyView(CraftIcon(shape: FoldedSheetShape(), size: 24,
                                        color: tabColor(0))))
            tabButton(1, "Codex",
                      AnyView(CraftIcon(shape: CodexBookShape(), size: 24,
                                        color: tabColor(1))))
            tabButton(2, "Collection",
                      AnyView(CraftIcon(shape: ShelfShape(), size: 24,
                                        color: tabColor(2), filled: true)))
            tabButton(3, "More",
                      AnyView(CraftIcon(shape: MoreBarsShape(), size: 24,
                                        color: tabColor(3), filled: true)))
        }
        .padding(.top, 8)
        .padding(.bottom, 4)
        .background(
            Washi.card
                .overlay(Rectangle().fill(Washi.grain.opacity(0.4)).frame(height: 1),
                         alignment: .top)
                .edgesIgnoringSafeArea(.bottom)
        )
    }

    private func tabColor(_ index: Int) -> Color {
        selectedTab == index ? Washi.terracotta : Washi.inkFaint.opacity(0.55)
    }

    private func tabButton(_ index: Int, _ label: String, _ icon: AnyView) -> some View {
        Button(action: {
            if selectedTab != index {
                selectedTab = index
                store.lightHaptic()
            }
        }) {
            VStack(spacing: 3) {
                icon
                Text(label)
                    .font(.washiSerif(11))
                    .foregroundColor(tabColor(index))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 2)
            .contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())
    }

    // MARK: Achievement toast

    @ViewBuilder private var toastOverlay: some View {
        if let text = store.toastText {
            VStack {
                HStack(spacing: 10) {
                    CraftIcon(shape: MedalShape(), size: 20, color: Washi.card, lineWidth: 1.6)
                    Text(text)
                        .font(.washiSerif(14))
                        .foregroundColor(Washi.card)
                        .lineLimit(2)
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 12)
                .background(Capsule().fill(Washi.indigo))
                .shadow(color: Washi.ink.opacity(0.25), radius: 8, x: 0, y: 4)
                .padding(.top, 8)
                Spacer()
            }
            .transition(.move(edge: .top).combined(with: .opacity))
            .zIndex(10)
        }
    }
}
