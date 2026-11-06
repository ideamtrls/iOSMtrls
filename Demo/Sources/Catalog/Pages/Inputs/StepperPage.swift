import SwiftUI
import iOSMtrls

struct StepperPage: View {
    static let entry = ComponentEntry(
        id: "stepper",
        category: .inputs,
        title: "Stepper",
        summary: "Flat row stepper for whole numbers",
        systemImage: "plusminus.circle",
        keywords: ["IMStepper", "Stepper", "count", "quantity", "guests", "increment"]
    ) { StepperPage() }

    var body: some View {
        ComponentPage(Self.entry, previewLayout: .fullBleed) {
            PreviewStepper()
                .background(IMTheme.Surface.primary)
        } loaded: {
            RoomBooking()
        }
    }

}

private struct PreviewStepper: View {
    @State private var guests = 2

    var body: some View {
        IMStepper("Guests", value: $guests, in: 1...12)
    }
}

private struct RoomBooking: View {
    @State private var adults = 2
    @State private var children = 0
    @State private var rooms = 1
    @State private var breakfasts = 2

    var body: some View {
        VStack(spacing: 0) {
            IMStepper("Adults", value: $adults, in: 1...8)
            IMDivider(inset: IMTheme.Spacing.lg)
            IMStepper("Children", value: $children, in: 0...6)
            IMDivider(inset: IMTheme.Spacing.lg)
            IMStepper("Rooms", value: $rooms, in: 1...4)
            IMDivider(inset: IMTheme.Spacing.lg)
            IMStepper(value: $breakfasts, in: 0...10, accessibilityLabel: "Breakfasts") {
                Label("Breakfast × \(breakfasts)", systemImage: "cup.and.saucer")
                    .accessibilityHidden(true)
            }
        }
        .imCard()
    }
}
