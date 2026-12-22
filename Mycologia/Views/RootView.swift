import StoreKit
import SwiftUI

struct RootView: View {
    @Environment(PlateStore.self) private var store
    @Environment(ReviewReminder.self) private var reviewReminder
    @Environment(\.requestReview) private var requestReview
    @Environment(\.scenePhase) private var scenePhase
    @State private var coverOpen = ScreenshotHooks.skipCover
    @State private var showNotice = ScreenshotHooks.skipCover && SafetyNotice.shouldShow

    var body: some View {
        @Bindable var store = store
        ZStack {
            TabView(selection: $store.selectedTab) {
                Tab("Folio", systemImage: "book.closed", value: AppTab.folio) {
                    FolioView()
                }
                Tab("Herbarium", systemImage: "square.grid.3x3", value: AppTab.herbarium) {
                    HerbariumView()
                }
                Tab("Mrs Hussey", systemImage: "person.crop.artframe", value: AppTab.hussey) {
                    HusseyView()
                }
            }
            .tint(Theme.carmine)
            .onAppear { if let tab = ScreenshotHooks.tab { store.selectedTab = tab } }

            if !coverOpen {
                CoverView {
                    coverOpen = true
                    if SafetyNotice.shouldShow {
                        withAnimation(.spring(duration: 0.4).delay(0.3)) { showNotice = true }
                    }
                }
                    .transition(.asymmetric(insertion: .identity,
                                            removal: .opacity.combined(with: .scale(scale: 1.04))))
                    .zIndex(1)
            }

            if showNotice {
                NoticeView {
                    SafetyNotice.acknowledged = true
                    withAnimation(.easeOut(duration: 0.25)) { showNotice = false }
                }
                .transition(.opacity.combined(with: .scale(scale: 0.96)))
                .zIndex(2)
            }
        }
        .onChange(of: scenePhase, initial: true) { _, phase in
            switch phase {
            case .active: reviewReminder.becameActive()
            case .background: reviewReminder.wentToBackground()
            default: break
            }
        }
        .onChange(of: reviewReminder.requests) {
            Task {
                // Let the closing plate settle first; iOS then decides whether the dialog appears.
                try? await Task.sleep(for: .seconds(1))
                requestReview()
            }
        }
    }
}
