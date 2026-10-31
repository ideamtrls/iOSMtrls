import SwiftUI

// The signal behind the "overlays always beat the FAB" rule. Every overlay
// presentation modifier — `.imSheet`, `.imBanner`, `.imToast`, `.imAlert`,
// `.imActionsOverlay`, `.imLoadingOverlay` — reports its presentation UP the
// view tree through this preference, and `.imFloatingActions` — the scene's
// floating hub — reads it to fade its button out of the way. Preferences flow
// child → parent, so the hub sees an overlay presented ANYWHERE inside the
// subtree it wraps, regardless of modifier attach order: the guarantee is
// structural, not a per-scene wiring convention. Overlays exist to take the
// user's attention, so none of them renders beneath a floating button. Pushed
// panels are navigation, not overlays — the FAB stays on top of those.
//
// Reporters OR into the subtree's accumulated value with
// `transformPreference` rather than setting it with `.preference`, so the
// reports of several overlay modifiers stacked on one scene root compose
// instead of the outermost clobbering the rest.

/// Preference that is `true` while any iOSMtrls overlay inside the reporting
/// subtree is presented — sheet, banner, toast, alert, actions overlay, or
/// loading overlay. `.imFloatingActions` consumes it to move its button out
/// of the overlay's way; a custom floating accessory can read it with
/// `overlayPreferenceValue(IMOverlayActivePreferenceKey.self) { … }`.
public struct IMOverlayActivePreferenceKey: PreferenceKey {
    public static let defaultValue = false

    public static func reduce(value: inout Bool, nextValue: () -> Bool) {
        value = value || nextValue()
    }
}
