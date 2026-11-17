# ``iOSMtrls``

A SwiftUI design system for iOS 26: floating-surface components and the tokens behind them.

## Overview

iOSMtrls inverts the usual Apple layering. In the default solid setting, floating surfaces
such as cards and buttons are pure white in light mode and pure black in dark mode, and chips
and tags are quiet washes. The surfaces sit on a page tuned to be a step away from them:
`secondarySystemBackground` in light mode and a custom near-black in dark mode. A surface lifts
with a two-layer drop shadow (a tight near cast plus a soft far one) instead of a lighter fill,
and a 0.5 pt hairline in the selection-ring gray outlines it wherever a shadow alone can't
separate it from the page. The library's signature navigation pattern is
the floating action button. Attached once at the scene root with
``SwiftUICore/View/imFloatingActions(isPresented:offset:alignment:bottomInset:accessibilityLabel:menu:)``,
it opens a blurred, bottom-anchored ``IMActionGrid`` of tiles holding the scene's actions in
place of a tab bar or a crowded toolbar, and it fades out whenever another overlay takes the
screen.

A screen has two layers. The backdrop (the page, an art backdrop, a photo, a sheet's
background) is what it stands on, and the surfaces above it (cards, buttons, chips, tags) float
on it. One setting, ``IMTokens/surfaceFill`` (``IMSurfaceFill``), decides how every surface
fills: opaque and solid by default, or frosted, blurring what lies behind it. A sheet is frosted
in either setting, and what it holds follows the setting. The remote's tiles, and the floating
action button that opens it, are solid in either setting. Reduce Transparency turns every
surface solid, sheets included.

Every public symbol carries the `IM` / `im` prefix. Stock-control stand-ins reuse the SwiftUI
concept name behind the prefix, such as ``IMTextField`` and ``IMSlider``. Where SwiftUI has a
publicly conformable style protocol, iOSMtrls ships a style instead of a wrapper view, so you
write `.buttonStyle(.imPrimary)` or `.toggleStyle(.imRow)`.

## Topics

### Essentials

- <doc:GettingStarted>
- <doc:Theming>
- <doc:FloatingActions>
- <doc:Motion>

### Foundations

- ``IMTheme``
- ``IMTokens``
- ``SwiftUICore/View/imTokens(_:)-(IMTokens)``
- ``SwiftUICore/View/imTokens(_:)-3f3pw``
- ``SwiftUICore/EnvironmentValues/imTokens``
- ``IMSemantic``
- ``IMElevation``
- ``SwiftUICore/View/imElevation(_:)``
- ``SwiftUICore/View/imHairline(_:color:width:)``
- ``IMSurfaceStyle``
- ``SwiftUICore/View/imSurfaceStyle(_:)``
- ``SwiftUICore/EnvironmentValues/imSurfaceStyle``
- ``IMSurfaceFill``
- ``IMBlur``
- ``IMContentBackground``
- ``IMArtTone``
- ``IMTextStyle``
- ``SwiftUICore/View/imContentBackground(_:)``
- ``SwiftUICore/EnvironmentValues/imContentBackground``
- ``SwiftUICore/EdgeInsets/imRow``
- ``SwiftUICore/EdgeInsets/imBlock``
- ``SwiftUICore/EdgeInsets/imTitleBar``
- ``IMPageHeader``
- ``IMSectionHeader``
- ``IMSectionHeaderStringLabel``
- ``SwiftUICore/View/imSectionTextForeground(_:)``
- ``SwiftUICore/EnvironmentValues/imSectionTextForeground``
- ``SwiftUICore/View/imStatusBarEdge()``
- ``IMStatusBarStyle``
- ``SwiftUICore/View/imStatusBar(_:)``
- ``SwiftUICore/View/imStatusBarTone(_:)``
- ``imInstantSwitch(_:)``
- ``SwiftUICore/View/imCrossfade(value:)``

### Actions

- ``SwiftUI/ButtonStyle/imPrimary``
- ``SwiftUI/ButtonStyle/imPrimary(elevation:)``
- ``SwiftUI/ButtonStyle/imSecondary``
- ``SwiftUI/ButtonStyle/imSecondary(elevation:)``
- ``SwiftUI/ButtonStyle/imGhost``
- ``IMPrimaryButtonStyle``
- ``IMSecondaryButtonStyle``
- ``IMGhostButtonStyle``
- ``IMIconButton``
- ``IMIconButtonSize``
- ``IMCardButton``
- ``IMCardButtonStringLabel``
- ``IMCardActionRow``
- ``IMFloatingActionButton``
- ``SwiftUICore/View/imFloatingActions(isPresented:offset:alignment:bottomInset:accessibilityLabel:menu:)``
- ``IMActionGrid``
- ``IMActionGridRow``
- ``IMActionGridButton``
- ``IMActionGridButtonStringLabel``
- ``IMFormActions``
- ``IMButtonPair``

### Inputs

- ``IMTextField``
- ``IMSecureField``
- ``IMSearchField``
- ``IMTextFieldAutofocus``
- ``SwiftUICore/View/imFocused(_:equals:)``
- ``IMTextEditor``
- ``IMFieldLabel``
- ``IMSlider``
- ``IMSliderDecoration``
- ``IMSliderDecorationView``
- ``IMStepper``
- ``IMColorPicker``
- ``SwiftUI/ToggleStyle/imRow``
- ``IMRowToggleStyle``
- ``SwiftUI/DatePickerStyle/imRow``
- ``SwiftUICore/View/imDatePickerTitle(_:)``
- ``IMRowDatePickerStyle``

### Selection

- ``IMSegmentedControl``
- ``IMMenuPicker``
- ``IMPickerOptions``
- ``IMChipGroup``
- ``IMFlowLayout``
- ``IMCalendar``
- ``IMSelectionMark``
- ``SwiftUICore/View/imSelectionCheck(_:)``

### Navigation

- ``SwiftUICore/View/imPanel(item:title:content:)``
- ``SwiftUICore/View/imPanel(item:title:trailing:content:)``
- ``SwiftUICore/View/imPanel(isPresented:title:content:)``
- ``SwiftUICore/View/imPanel(isPresented:title:trailing:content:)``
- ``SwiftUICore/View/imPanelChrome(title:)``
- ``SwiftUICore/View/imPanelChrome(title:trailing:)``
- ``SwiftUICore/View/imKeepsPlace(isShowing:)``
- ``SwiftUICore/View/imArtPanelChrome(title:subtitle:isScrolled:)``
- ``IMToolbar``
- ``IMToolbarButton``
- ``IMTabs``
- ``IMTab``
- ``IMTabsBuilder``
- ``IMPageIndicator``

### Layout

- ``SwiftUICore/View/imCard(padding:radius:elevation:)``
- ``SwiftUICore/View/imRowPadding()``
- ``IMSection``
- ``SwiftUI/DisclosureGroupStyle/imCard``
- ``IMCardDisclosureGroupStyle``
- ``IMDivider``

### Lists

- ``IMListRow``
- ``IMListRowStringLabel``
- ``IMListCard``
- ``IMReorderableRowList``
- ``IMReorderableCardList``
- ``IMSwipeableRow``
- ``IMSwipeAction``
- ``SwiftUI/LabeledContentStyle/imRow``
- ``IMRowLabeledContentStyle``

### Feedback

- ``SwiftUICore/View/imBanner(item:onTap:)``
- ``IMBanner``
- ``SwiftUICore/View/imToast(item:anchor:)``
- ``IMToast``
- ``SwiftUICore/View/imLoadingOverlay(isPresented:message:)``
- ``IMEmptyState``
- ``IMEmptyStateAction``
- ``IMEmptyStateActionButton``
- ``IMSkeleton``
- ``SwiftUICore/View/imShimmer()``
- ``SwiftUI/ProgressViewStyle/imSpinner``
- ``SwiftUI/ProgressViewStyle/imSpinner(compact:)``
- ``SwiftUI/ProgressViewStyle/imBar``
- ``IMSpinnerProgressViewStyle``
- ``IMBarProgressViewStyle``

### Overlays

- ``SwiftUICore/View/imSheet(isPresented:height:title:content:)``
- ``SwiftUICore/View/imSheet(item:height:title:content:)``
- ``IMSheetHeight``
- ``SwiftUICore/View/imDiscardGuard(_:)``
- ``SwiftUICore/View/imAlert(item:)``
- ``IMAlert``
- ``SwiftUICore/View/imActionsOverlay(isPresented:content:)``
- ``SwiftUICore/View/imSpotlight(item:title:content:actions:)``
- ``SwiftUICore/View/imSpotlight(item:title:content:)``
- ``SwiftUICore/View/imPickerSpotlight(isPresented:title:content:)``
- ``SwiftUICore/View/imHoldable(_:isEnabled:)``
- ``SwiftUICore/View/imHoldable(isEnabled:onHold:)``
- ``IMBackdropBlur``
- ``SwiftUICore/View/imPausedBackdrop(_:blur:)``
- ``SwiftUICore/View/imPausedBackdrop(_:blur:crossfading:)``
- ``IMPausedScrim``
- ``IMOverlayActivePreferenceKey``

### Data Display

- ``IMAvatar``
- ``IMBadge``
- ``SwiftUICore/View/imBadge(tint:)``
- ``SwiftUICore/View/imBadge(count:tint:)``
- ``IMTag``
- ``IMTagTint``
- ``IMTagStringLabel``
- ``IMRemoteImage``
- ``IMRemoteImageFallback``
- ``IMArtThumbnail``
- ``IMArtCard``
- ``IMImagePipeline``
- ``SwiftUICore/View/imArtBackdrop(blur:lightWash:darkWash:tone:substrate:)``
- ``SwiftUICore/View/imArtBackdrop(crossfading:blur:lightWash:darkWash:tone:substrate:)``
- ``SwiftUICore/View/imArtBackdrop(url:blur:lightWash:darkWash:tone:)``
- ``SwiftUICore/View/imArtRow(substrate:)``
- ``SwiftUICore/View/imArtRow(url:)``
- ``SwiftUICore/View/imArtRows(lightWash:darkWash:tone:)``
- ``SwiftUICore/View/imArtText()``
- ``IMTimeline``
- ``IMTimelineRow``
- ``IMTimelineDot``
- ``IMTimelineLabel``
- ``SwiftUICore/View/imTimelineFirstLine(_:)``
- ``IMTimelinePosition``
- ``IMCardStack``
- ``IMCardStackSwipeDirection``
- ``IMCarousel``
