import SwiftUI

@main
struct ZaxinApp: App {
    @StateObject private var store = ZaxinStore()

    var body: some Scene {
        WindowGroup {
            HomeView()
                .environmentObject(store)
                .tint(.primary)
                .preferredColorScheme(nil)
        }
    }
}
