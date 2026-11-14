import SwiftUI
import iOSMtrls

@main
struct DemoApp: App {
    init() {
        // Remote images (IMRemoteImage, the scenes' photos) fetch through
        // URLSession.shared; give its cache room so revisiting a page or
        // scene reads from memory or disk instead of the network.
        URLCache.shared = URLCache(
            memoryCapacity: 32 * 1024 * 1024,
            diskCapacity: 256 * 1024 * 1024,
            directory: nil
        )
    }

    var body: some Scene {
        WindowGroup {
            CatalogRoot()
                // The status bar follows the tone under it; inside the
                // inspection settings, so it reads the scheme on screen.
                .imStatusBar()
                .catalogInspection()
        }
    }
}
