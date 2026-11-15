import SnapshotTesting
import SwiftUI
import UIKit
import XCTest
@testable import iOSMtrls

/// What VoiceOver reads: the accessibility elements a hosted view exposes,
/// each label spoken once.
@MainActor
final class AccessibilityTests: XCTestCase {
    // MARK: - Row toggle

    func testRowToggleSpeaksItsLabelOnce() {
        let elements = accessibilityElements(of:
            Toggle("Push alerts", isOn: .constant(true))
                .toggleStyle(.imRow)
        )
        XCTAssertEqual(elements.map(\.label), ["Push alerts"])
        XCTAssertEqual(elements.first?.value, "1")
    }

    func testRowToggleSpeaksAMultiLineLabelOnce() {
        let elements = accessibilityElements(of:
            Toggle(isOn: .constant(false)) {
                VStack(alignment: .leading) {
                    Text("Background refresh")
                    Text("Update content when on Wi-Fi")
                }
            }
            .toggleStyle(.imRow)
        )
        XCTAssertEqual(elements.map(\.label), ["Background refresh, Update content when on Wi-Fi"])
    }

    // MARK: - Banner

    func testBannerIsOneElement() {
        let elements = accessibilityElements(of:
            Color.clear.imBanner(item: .constant(Self.banner))
        )
        XCTAssertEqual(elements.map(\.label), ["Your code is 482 913, Tap to fill it in"])
        XCTAssertFalse(elements.first?.traits.contains(.button) ?? true)
    }

    /// Severity isn't color and shape alone: a success, warning, or
    /// destructive banner speaks it ahead of the title; info doesn't.
    func testBannerSpeaksItsSeverity() {
        let expected: [(IMBanner.Style, String)] = [
            (.info, "Upload failed, Check your connection"),
            (.success, "Success, Upload failed, Check your connection"),
            (.warning, "Warning, Upload failed, Check your connection"),
            (.destructive, "Error, Upload failed, Check your connection"),
        ]
        for (style, label) in expected {
            let item = IMBanner.Item(
                title: "Upload failed",
                message: "Check your connection",
                style: style,
                duration: .seconds(60)
            )
            let labels = accessibilityElements(of: Color.clear.imBanner(item: .constant(item))).map(\.label)
            XCTAssertEqual(labels, [label], "\(style)")
        }
    }

    func testTappableBannerIsOneButton() {
        var tapped: [IMBanner.Item] = []
        let elements = accessibilityElements(of:
            Color.clear.imBanner(item: .constant(Self.banner), onTap: { tapped.append($0) })
        )
        XCTAssertEqual(elements.map(\.label), ["Your code is 482 913, Tap to fill it in"])
        XCTAssertTrue(elements.first?.traits.contains(.button) ?? false)
        // VoiceOver's double tap runs the banner's tap action.
        XCTAssertEqual(elements.first?.object.accessibilityActivate(), true)
        XCTAssertEqual(tapped, [Self.banner])
    }

    /// The banner dismisses before its tap action runs, so the action can
    /// present the next banner without the dismissal clearing it.
    func testBannerTapActionCanPresentAnotherBanner() {
        let followUp = IMBanner.Item(title: "Code filled in", style: .success, duration: .seconds(60))
        let presented = BannerBox(Self.banner)
        let elements = accessibilityElements(of:
            Color.clear.imBanner(
                item: Binding(get: { presented.item }, set: { presented.item = $0 }),
                onTap: { _ in presented.item = followUp }
            )
        )
        XCTAssertEqual(elements.first?.object.accessibilityActivate(), true)
        XCTAssertEqual(presented.item, followUp)
    }

    // MARK: - Text fields

    func testTextFieldIsNamedByItsPlaceholder() {
        let field = accessibilityElements(of:
            IMTextField(text: .constant("ada@example.com"), placeholder: "Email")
        ).first { $0.value == "ada@example.com" }
        XCTAssertEqual(field?.label, "Email")
    }

    func testSecureFieldIsNamedByItsPlaceholder() {
        let labels = accessibilityElements(of:
            IMSecureField(text: .constant("lovelace1843"), placeholder: "Password")
        ).map(\.label)
        XCTAssertEqual(labels, ["Password", "Show password"])
    }

    func testSearchFieldIsNamedByItsPlaceholder() {
        let field = accessibilityElements(of:
            IMSearchField(text: .constant("design tokens"))
        ).first { $0.value == "design tokens" }
        XCTAssertEqual(field?.label, "Search")
    }

    /// An empty field needs no label: UIKit reports its placeholder as the
    /// value, and VoiceOver names the field by that.
    func testEmptyTextFieldTakesNoLabel() {
        let labels = accessibilityElements(of:
            IMTextField(text: .constant(""), placeholder: "Email")
        ).map(\.label)
        XCTAssertEqual(labels, [nil])
    }

    /// The drawn placeholder is hidden, so the editor is one element, named
    /// by its placeholder (the label lives on the text view, which UIKit
    /// reports only while an assistive technology runs; `axe` on the catalog
    /// page lists the one named `TextArea`). The label itself is not pinned
    /// here: hostless, SwiftUI's label on the text view is not readable (the
    /// text view is no element and reports no label), and no other element
    /// carries it without changing what VoiceOver hears. Hostless, no stray placeholder
    /// text is left to land on.
    func testTextEditorPlaceholderIsNotASeparateElement() {
        for text in ["", "Bring the tent"] {
            let labels = accessibilityElements(of:
                IMTextEditor(text: .constant(text), placeholder: "Notes")
            ).map(\.label)
            XCTAssertFalse(labels.contains("Notes"), "text: \(text)")
        }
    }

    // MARK: - Calendar

    /// The selected day carries the selected trait; its neighbor doesn't.
    func testCalendarSelectedDayIsSelected() throws {
        let elements = accessibilityElements(of:
            Self.calendar(selection: SnapshotClock.date(2025, 6, 18))
        )
        let selected = try XCTUnwrap(elements.first { $0.label == "Wednesday, June 18, 2025" })
        let other = try XCTUnwrap(elements.first { $0.label == "Thursday, June 19, 2025" })
        XCTAssertTrue(selected.traits.contains(.selected))
        XCTAssertFalse(other.traits.contains(.selected))
    }

    /// A day speaks its whole event count, though only three dots draw.
    func testCalendarDaySpeaksItsEventCount() throws {
        let elements = accessibilityElements(of:
            Self.calendar(markers: { day in
                let number = SnapshotClock.calendar.component(.day, from: day)
                return number == 18 ? 5 : number == 19 ? 1 : 0
            })
        )
        let eighteenth = try XCTUnwrap(elements.first { $0.label == "Wednesday, June 18, 2025" })
        let nineteenth = try XCTUnwrap(elements.first { $0.label == "Thursday, June 19, 2025" })
        let twentieth = try XCTUnwrap(elements.first { $0.label == "Friday, June 20, 2025" })
        XCTAssertEqual(eighteenth.value, "5 events")
        XCTAssertEqual(nineteenth.value, "1 event")
        XCTAssertTrue(twentieth.value?.isEmpty ?? true)
    }

    /// Today says so ahead of its events.
    func testCalendarTodaySaysTodayAndItsEvents() throws {
        let now = Date()
        let label = now.formatted(Date.FormatStyle(
            date: .complete, time: .omitted,
            locale: SnapshotClock.locale, calendar: SnapshotClock.calendar,
            timeZone: SnapshotClock.calendar.timeZone
        ))
        let elements = accessibilityElements(of:
            IMCalendar(month: now, selection: .constant(now), markers: { day in
                SnapshotClock.calendar.isDate(day, inSameDayAs: now) ? 1 : 0
            })
            .environment(\.calendar, SnapshotClock.calendar)
            .environment(\.locale, SnapshotClock.locale)
        )
        let today = try XCTUnwrap(elements.first { $0.label == label })
        XCTAssertEqual(today.value, "Today, 1 event")
        XCTAssertTrue(today.traits.contains(.selected))
    }

    /// With a long-press action, every day offers it to VoiceOver as a
    /// "Preview" action, which passes that day's start.
    func testCalendarDayOffersPreviewAction() throws {
        var held: [Date] = []
        let elements = accessibilityElements(of:
            Self.calendar(onLongPress: { held.append($0) })
        )
        let day = try XCTUnwrap(elements.first { $0.label == "Wednesday, June 18, 2025" })
        XCTAssertTrue(day.traits.contains(.button))
        let preview = try XCTUnwrap(day.object.accessibilityCustomActions?.first { $0.name == "Preview" })
        XCTAssertTrue(perform(preview))
        XCTAssertEqual(held, [SnapshotClock.calendar.startOfDay(for: SnapshotClock.date(2025, 6, 18))])
    }

    /// Without one, a day is a plain button with no extra actions.
    func testCalendarDayWithoutLongPressHasNoActions() throws {
        let elements = accessibilityElements(of: Self.calendar(onLongPress: nil))
        let day = try XCTUnwrap(elements.first { $0.label == "Wednesday, June 18, 2025" })
        XCTAssertTrue(day.traits.contains(.button))
        XCTAssertEqual(day.object.accessibilityCustomActions?.count ?? 0, 0)
    }

    // MARK: - Row date picker

    /// The pill is sized for its own text, so it shows the selection in full
    /// whatever today's date is.
    func testDatePickerShowsTheFullDateWhateverToday() throws {
        let pills = datePickerPills(of:
            DatePicker("Due", selection: .constant(SnapshotClock.date(2027, 12, 31)), displayedComponents: .date)
        )
        let pill = try XCTUnwrap(pills.first)
        XCTAssertEqual(pills.count, 1)
        XCTAssertEqual(pill.value, "Dec 31, 2027")
    }

    /// The pills format the selection with the environment's locale.
    func testDatePickerFollowsTheLocale() {
        let pills = datePickerPills(
            of: DatePicker("Reminder", selection: .constant(SnapshotClock.reference), displayedComponents: [.date, .hourAndMinute]),
            locale: Locale(identifier: "en_GB")
        )
        XCTAssertEqual(pills.map(\.label), ["18 Jun 2025", "09:41"])
    }

    /// Each pill reads the way the system's compact pill does: alone, a date
    /// pill is "Date Picker" valued with the date and a time pill "Time
    /// Picker" valued with the time; side by side, each is named by its text.
    func testDatePickerPillsReadLikeTheSystemPills() {
        let cases: [(DatePickerComponents, [String], [String])] = [
            (.date, ["Date Picker"], ["Jun 18, 2025"]),
            (.hourAndMinute, ["Time Picker"], ["9:41\u{202F}AM"]),
            ([.date, .hourAndMinute], ["Jun 18, 2025", "9:41\u{202F}AM"], ["", ""]),
        ]
        for (components, labels, values) in cases {
            let pills = datePickerPills(of:
                DatePicker("Reminder", selection: .constant(SnapshotClock.reference), displayedComponents: components)
            )
            XCTAssertEqual(pills.map(\.label), labels, "\(components)")
            // Side by side the pills carry no value at all; alone, each
            // carries its text.
            XCTAssertEqual(pills.map(\.value), values.map { $0.isEmpty ? nil : $0 }, "\(components)")
        }
    }

    /// The pills format in the environment's time zone, not the process's:
    /// 9:41 AM in New York is 2:41 PM in London, and past midnight in
    /// Auckland (June 19, 1:41 AM), where the date rolls over too.
    func testDatePickerFollowsTheTimeZone() throws {
        let both: DatePickerComponents = [.date, .hourAndMinute]
        let london = datePickerPills(
            of: DatePicker("Reminder", selection: .constant(SnapshotClock.reference), displayedComponents: both),
            timeZone: try XCTUnwrap(TimeZone(identifier: "Europe/London"))
        )
        XCTAssertEqual(london.map(\.label), ["Jun 18, 2025", "2:41\u{202F}PM"])

        let auckland = datePickerPills(
            of: DatePicker("Reminder", selection: .constant(SnapshotClock.reference), displayedComponents: both),
            timeZone: try XCTUnwrap(TimeZone(identifier: "Pacific/Auckland"))
        )
        XCTAssertEqual(auckland.map(\.label), ["Jun 19, 2025", "1:41\u{202F}AM"])
    }

    /// The date pill formats in the environment's calendar: the same day
    /// reads in the Japanese era calendar as "Jun 18, Reiwa 7".
    func testDatePickerFollowsTheCalendar() {
        let pills = datePickerPills(
            of: DatePicker("Due", selection: .constant(SnapshotClock.reference), displayedComponents: .date),
            calendar: Calendar(identifier: .japanese)
        )
        XCTAssertEqual(pills.map(\.value), ["Jun 18, Reiwa 7"])
    }

    /// A disabled picker's pills are buttons VoiceOver reports as dimmed.
    func testDisabledDatePickerIsNotAButtonThatOpens() {
        let pills = datePickerPills(of:
            DatePicker("Reminder", selection: .constant(SnapshotClock.reference))
                .disabled(true)
        )
        XCTAssertEqual(pills.count, 2)
        for pill in pills {
            XCTAssertTrue(pill.traits.contains(.notEnabled), pill.label ?? "")
        }
    }

    // MARK: - Status bar edge

    // MARK: - Kept place

    /// Roots kept in place under one another: only the showing one has
    /// elements, whether the hidden ones scroll or not.
    func testHiddenKeptPlaceRootsHaveNoElements() {
        for showing in ["Feed", "Downloads", "Player"] {
            let elements = accessibilityElements(of:
                ZStack {
                    VStack {
                        IMPageHeader("Feed")
                        Text("Yesterday")
                    }
                    .imKeepsPlace(isShowing: showing == "Feed")
                    VStack(alignment: .leading) {
                        IMPageHeader("Downloads")
                        Text("Nothing Downloaded")
                    }
                    .imKeepsPlace(isShowing: showing == "Downloads")
                    Text("Nothing Playing")
                        .imKeepsPlace(isShowing: showing == "Player")
                }
            )
            let expected = [
                "Feed": ["Feed", "Yesterday"],
                "Downloads": ["Downloads", "Nothing Downloaded"],
                "Player": ["Nothing Playing"],
            ][showing]
            XCTAssertEqual(elements.compactMap(\.label), expected, "showing \(showing)")
        }
    }

    func testStatusBarEdgeAddsNoElement() {
        let elements = accessibilityElements(of:
            Text("Settings")
                .imStatusBarEdge()
        )
        XCTAssertEqual(elements.map(\.label), ["Settings"])
    }

    // MARK: - Sheet title

    /// A sheet's title is a heading, read ahead of the sheet's content.
    func testSheetTitleIsAHeadingAheadOfTheContent() {
        let elements = accessibilityElements(of:
            Color.clear.imSheet(isPresented: .constant(true), height: .content, title: "Help") {
                Text("Where's my sign-in code?")
            }
        )
        let labels = elements.map(\.label)
        let title = labels.firstIndex(of: "Help")
        let body = labels.firstIndex(of: "Where's my sign-in code?")
        XCTAssertNotNil(title)
        XCTAssertNotNil(body)
        if let title, let body {
            XCTAssertLessThan(title, body)
            XCTAssertTrue(elements[title].traits.contains(.header))
        }
    }

    /// An untitled sheet adds no heading.
    func testUntitledSheetHasNoHeading() {
        let elements = accessibilityElements(of:
            Color.clear.imSheet(isPresented: .constant(true), height: .content) {
                Text("Where's my sign-in code?")
            }
        )
        XCTAssertFalse(elements.contains { $0.traits.contains(.header) })
    }

    // MARK: - Sheet discard guard

    /// An unchanged sheet closes on the escape gesture, without asking.
    func testUnchangedSheetClosesOnEscape() throws {
        let box = ChoiceBox(true)
        let host = hosted(Self.draftSheet(box, hasChanges: false))
        try escape(in: host)
        let closed = XCTNSPredicateExpectation(
            predicate: NSPredicate { _, _ in MainActor.assumeIsolated { !box.value } },
            object: nil
        )
        wait(for: [closed], timeout: 2)
    }

    /// With changes, the escape gesture leaves the sheet up and asks
    /// "Discard Changes?" with its two buttons.
    func testChangedSheetAsksBeforeClosing() throws {
        let box = ChoiceBox(true)
        let host = hosted(Self.draftSheet(box, hasChanges: true))
        let elements = try promptAfterEscape(in: host)
        XCTAssertTrue(box.value)
        XCTAssertTrue(elements.contains { $0.label == "Discard Changes?" })
        let buttons = elements.filter { $0.traits.contains(.button) }.compactMap(\.label)
        XCTAssertTrue(buttons.contains("Keep Editing"))
        XCTAssertTrue(buttons.contains("Discard Changes"))
    }

    /// A titled sheet asks too: the guard reports through the title bar.
    func testTitledSheetAsksBeforeClosing() throws {
        let box = ChoiceBox(true)
        let host = hosted(
            Color.clear.imSheet(
                isPresented: Binding(get: { box.value }, set: { box.value = $0 }),
                title: "Checkout"
            ) {
                Text("Draft")
                    .imDiscardGuard(true)
            }
        )
        XCTAssertTrue(accessibilityElements(in: host).contains { $0.label == "Checkout" })
        let elements = try promptAfterEscape(in: host)
        XCTAssertTrue(box.value)
        XCTAssertTrue(elements.contains { $0.label == "Discard Changes?" })
    }

    /// Keep Editing takes the prompt away and leaves the sheet up.
    func testKeepEditingKeepsTheSheet() throws {
        let box = ChoiceBox(true)
        let host = hosted(Self.draftSheet(box, hasChanges: true))
        let keep = try XCTUnwrap(promptAfterEscape(in: host).first { $0.label == "Keep Editing" })
        XCTAssertEqual(keep.object.accessibilityActivate(), true)
        let labels = accessibilityElements(in: host) { elements in
            !elements.contains { $0.label == "Discard Changes?" }
        }.map(\.label)
        XCTAssertTrue(box.value)
        XCTAssertFalse(labels.contains("Discard Changes?"))
        XCTAssertFalse(labels.contains("Keep Editing"))
        XCTAssertFalse(labels.contains("Discard Changes"))
        XCTAssertTrue(labels.contains("Draft"))
    }

    /// Discard Changes closes the sheet.
    func testDiscardChangesClosesTheSheet() throws {
        let box = ChoiceBox(true)
        let host = hosted(Self.draftSheet(box, hasChanges: true))
        let discard = try XCTUnwrap(promptAfterEscape(in: host).first { $0.label == "Discard Changes" })
        XCTAssertEqual(discard.object.accessibilityActivate(), true)
        let closed = XCTNSPredicateExpectation(
            predicate: NSPredicate { _, _ in MainActor.assumeIsolated { !box.value } },
            object: nil
        )
        wait(for: [closed], timeout: 2)
    }

    // MARK: - Art panel chrome

    /// The art chrome's back chip reads "Back", and its title is a heading.
    func testArtPanelChromeBackAndHeader() {
        let elements = accessibilityElements(of:
            Color.clear.imArtPanelChrome(
                title: "Street Fight",
                subtitle: "American Food · 3 songs · 11 min",
                isScrolled: false
            )
        )
        XCTAssertTrue(elements.contains { $0.label == "Back" })
        let title = elements.first { $0.label == "Street Fight" }
        XCTAssertNotNil(title)
        XCTAssertTrue(title?.traits.contains(.header) ?? false)
    }

    // MARK: - Chip group

    /// A single-choice group marks only the chosen chip as selected.
    func testSingleChoiceChipIsTheOnlySelected() throws {
        let elements = accessibilityElements(of:
            IMChipGroup(["All", "Favorites", "Kyoto"], id: \.self, label: \.self, selection: .constant("Favorites"))
        )
        XCTAssertEqual(elements.map(\.label), ["All", "Favorites", "Kyoto"])
        XCTAssertTrue(elements.allSatisfy { $0.traits.contains(.button) })
        XCTAssertEqual(elements.filter { $0.traits.contains(.selected) }.map(\.label), ["Favorites"])
    }

    /// A tap chooses the chip; tapping the chosen chip keeps it chosen.
    func testSingleChoiceChipTapChooses() throws {
        let box = ChoiceBox("All")
        let elements = accessibilityElements(of:
            IMChipGroup(
                ["All", "Favorites", "Kyoto"], id: \.self, label: \.self,
                selection: Binding(get: { box.value }, set: { box.value = $0 })
            )
        )
        let kyoto = try XCTUnwrap(elements.first { $0.label == "Kyoto" })
        XCTAssertEqual(kyoto.object.accessibilityActivate(), true)
        XCTAssertEqual(box.value, "Kyoto")
        XCTAssertEqual(kyoto.object.accessibilityActivate(), true)
        XCTAssertEqual(box.value, "Kyoto")
    }

    /// A set selection still toggles membership.
    func testMultiChoiceChipTapStillToggles() throws {
        let box = ChoiceBox<Set<String>>(["All"])
        let elements = accessibilityElements(of:
            IMChipGroup(
                ["All", "Favorites", "Kyoto"], id: \.self, label: \.self,
                selection: Binding(get: { box.value }, set: { box.value = $0 })
            )
        )
        let kyoto = try XCTUnwrap(elements.first { $0.label == "Kyoto" })
        let all = try XCTUnwrap(elements.first { $0.label == "All" })
        XCTAssertEqual(kyoto.object.accessibilityActivate(), true)
        XCTAssertEqual(box.value, ["All", "Kyoto"])
        XCTAssertEqual(all.object.accessibilityActivate(), true)
        XCTAssertEqual(box.value, ["Kyoto"])
    }

    // MARK: - Segmented control

    private static let ranges: [IMSegmentedControl<String>.Option] = [
        .init(label: "Day", value: "day"), .init(label: "Week", value: "week"), .init(label: "Month", value: "month"),
    ]

    /// Each segment is a button; only the chosen one is selected.
    func testSegmentedControlMarksOnlyTheChosenSegmentSelected() {
        let elements = accessibilityElements(of: IMSegmentedControl(selection: .constant("week"), options: Self.ranges))
        XCTAssertEqual(elements.map(\.label), ["Day", "Week", "Month"])
        XCTAssertTrue(elements.allSatisfy { $0.traits.contains(.button) })
        XCTAssertEqual(elements.filter { $0.traits.contains(.selected) }.map(\.label), ["Week"])
    }

    /// A tap chooses that segment's value; tapping the chosen one keeps it.
    func testSegmentedControlTapChoosesOneValue() throws {
        let box = ChoiceBox("week")
        let elements = accessibilityElements(of:
            IMSegmentedControl(selection: Binding(get: { box.value }, set: { box.value = $0 }), options: Self.ranges)
        )
        let month = try XCTUnwrap(elements.first { $0.label == "Month" })
        XCTAssertEqual(month.object.accessibilityActivate(), true)
        XCTAssertEqual(box.value, "month")
        XCTAssertEqual(month.object.accessibilityActivate(), true)
        XCTAssertEqual(box.value, "month")
    }

    // MARK: - Card stack

    /// Only the top card is an element; the peeks behind it are hidden.
    /// An event stack offers the default swipe names.
    func testCardStackShowsOnlyItsTopCard() throws {
        let elements = accessibilityElements(of:
            IMCardStack(["One", "Two", "Three"], id: \.self, onSwipe: { _, _ in }) { Text($0) }
                .frame(width: 200, height: 200)
        )
        XCTAssertEqual(elements.map(\.label), ["One"])
        XCTAssertEqual(actionNames(of: try XCTUnwrap(elements.first)), ["Swipe Right", "Swipe Left"])
    }

    /// A card of several parts is read as one element, which carries the
    /// actions.
    func testCardStackReadsATopCardAsOneElement() throws {
        let elements = accessibilityElements(of:
            IMCardStack(["One", "Two"], id: \.self, onSwipe: { _, _ in }) { title in
                VStack {
                    Image(systemName: "star").accessibilityLabel("Star")
                    Text(title)
                }
            }
            .frame(width: 200, height: 200)
        )
        XCTAssertEqual(elements.map(\.label), ["Star, One"])
        XCTAssertEqual(actionNames(of: try XCTUnwrap(elements.first)), ["Swipe Right", "Swipe Left"])
    }

    /// A peek is hidden even when its content is a button: the top card is
    /// the only element, a button that carries the swipes, Like then Pass.
    func testCardStackHidesPeeksThatAreButtons() throws {
        let elements = accessibilityElements(of:
            IMCardStack(
                ["One", "Two", "Three"], id: \.self,
                accessibilityLeftAction: "Pass", accessibilityRightAction: "Like",
                onSwipe: { _, _ in }
            ) { Button($0) {} }
                .frame(width: 200, height: 200)
        )
        XCTAssertEqual(elements.map(\.label), ["One"])
        let top = try XCTUnwrap(elements.first)
        XCTAssertTrue(top.traits.contains(.button))
        XCTAssertEqual(top.object.accessibilityCustomActions?.map(\.name), ["Like", "Pass"])
    }

    /// A peek is hidden even when its content is a labeled remote image: the
    /// top cover is the only element, an image that carries Next, then
    /// Previous.
    func testCardStackHidesPeeksThatAreLabeledImages() throws {
        let elements = accessibilityElements(of:
            IMCardStack(["One", "Two", "Three", "Four"], id: \.self, currentIndex: .constant(1)) { title in
                IMRemoteImage(url: nil, accessibilityLabel: "Cover, \(title)")
            }
            .frame(width: 200, height: 200)
        )
        XCTAssertEqual(elements.map(\.label), ["Cover, Two"])
        let top = try XCTUnwrap(elements.first)
        XCTAssertTrue(top.traits.contains(.image))
        XCTAssertEqual(top.object.accessibilityCustomActions?.map(\.name), ["Next", "Previous"])
    }

    /// An event stack takes its swipes' names from the caller.
    func testCardStackNamesItsSwipes() throws {
        let elements = accessibilityElements(of: Self.namedStack { _, _ in })
        XCTAssertEqual(elements.map(\.label), ["One"])
        XCTAssertEqual(actionNames(of: try XCTUnwrap(elements.first)), ["Like", "Pass"])
    }

    /// A named swipe takes the drag's path: the card flings off, then
    /// `onSwipe` hears the direction.
    func testNamedCardStackSwipeReportsItsDirection() throws {
        for (name, direction) in [("Like", IMCardStackSwipeDirection.right), ("Pass", .left)] {
            let box = ChoiceBox<IMCardStackSwipeDirection?>(nil)
            let elements = accessibilityElements(of: Self.namedStack { _, swiped in box.value = swiped })
            let top = try XCTUnwrap(elements.first)
            let action = try XCTUnwrap(top.object.accessibilityCustomActions?.first { $0.name == name })
            XCTAssertTrue(perform(action))
            let reported = XCTNSPredicateExpectation(
                predicate: NSPredicate { _, _ in MainActor.assumeIsolated { box.value == direction } },
                object: nil
            )
            wait(for: [reported], timeout: 2)
        }
    }

    /// A bound stack shows the card at its index and offers both steps.
    func testBoundCardStackOffersNextAndPrevious() throws {
        let elements = accessibilityElements(of: Self.boundStack(index: .constant(1)))
        XCTAssertEqual(elements.map(\.label), ["Two"])
        XCTAssertEqual(actionNames(of: try XCTUnwrap(elements.first)), ["Next", "Previous"])
    }

    /// A step is offered only when there's a card to move to.
    func testBoundCardStackActionsStopAtTheEnds() throws {
        let first = try XCTUnwrap(accessibilityElements(of: Self.boundStack(index: .constant(0))).first)
        XCTAssertEqual(actionNames(of: first), ["Next"])
        let last = try XCTUnwrap(accessibilityElements(of: Self.boundStack(index: .constant(3))).first)
        XCTAssertEqual(actionNames(of: last), ["Previous"])
        let wrapping = try XCTUnwrap(accessibilityElements(of: Self.boundStack(index: .constant(3), wraps: true)).first)
        XCTAssertEqual(actionNames(of: wrapping), ["Next", "Previous"])
    }

    /// "Previous" takes the right-swipe path, which writes the index at once.
    func testBoundCardStackPreviousStepsBackAtOnce() throws {
        let box = ChoiceBox(2)
        let elements = accessibilityElements(of:
            Self.boundStack(index: Binding(get: { box.value }, set: { box.value = $0 }))
        )
        let top = try XCTUnwrap(elements.first)
        let previous = try XCTUnwrap(top.object.accessibilityCustomActions?.first { $0.name == "Previous" })
        XCTAssertTrue(perform(previous))
        XCTAssertEqual(box.value, 1)
    }

    /// "Next" takes the left-swipe path: the card flings off, then the index
    /// moves on.
    func testBoundCardStackNextStepsAfterTheFling() throws {
        let box = ChoiceBox(1)
        let elements = accessibilityElements(of:
            Self.boundStack(index: Binding(get: { box.value }, set: { box.value = $0 }))
        )
        let top = try XCTUnwrap(elements.first)
        let next = try XCTUnwrap(top.object.accessibilityCustomActions?.first { $0.name == "Next" })
        XCTAssertTrue(perform(next))
        let stepped = XCTNSPredicateExpectation(
            predicate: NSPredicate { _, _ in MainActor.assumeIsolated { box.value == 2 } },
            object: nil
        )
        wait(for: [stepped], timeout: 2)
    }

    // MARK: - Remote image

    /// A labeled remote image is one image element, named by its label.
    func testLabeledRemoteImageIsOneImage() throws {
        let elements = accessibilityElements(of:
            IMRemoteImage(url: nil, size: 96, accessibilityLabel: "Album cover")
        )
        XCTAssertEqual(elements.map(\.label), ["Album cover"])
        XCTAssertTrue(try XCTUnwrap(elements.first).traits.contains(.image))
    }

    /// An unlabeled remote image is decorative: no element at all.
    func testUnlabeledRemoteImageIsHidden() {
        let elements = accessibilityElements(of: IMRemoteImage(url: nil, size: 96))
        XCTAssertEqual(elements.map(\.label), [])
    }

    // MARK: - Slider

    // The native slider is a UIKit `UISlider`, which reports its name and
    // value only while an assistive technology runs, so hostless it is one
    // element with neither. These pin what the row adds around it: nothing.

    /// Text readouts flanking the track are not elements; the row is the
    /// slider alone.
    func testSliderTextDecorationsAreNotElements() {
        let elements = accessibilityElements(of:
            IMSlider(
                value: .constant(62), in: 0...223,
                leading: .text("1:02"), trailing: .text("−2:41"),
                accessibilityValue: "1:02 of 3:43", accessibilityLabel: "Track position"
            )
        )
        XCTAssertEqual(elements.map { $0.object is UISlider }, [true], "\(elements.map(\.label))")
    }

    /// Icon decorations are not elements; the row is the slider alone.
    func testSliderIconDecorationsAreNotElements() {
        let elements = accessibilityElements(of:
            IMSlider(
                value: .constant(0.5), in: 0...1,
                leading: .icon("speaker.fill"), trailing: .icon("speaker.wave.3.fill"),
                accessibilityLabel: "Volume"
            )
        )
        XCTAssertEqual(elements.map { $0.object is UISlider }, [true], "\(elements.map(\.label))")
    }

    /// The label drawn above the track is not an element of its own; the
    /// slider speaks it.
    func testSliderLabelIsNotASeparateElement() {
        let elements = accessibilityElements(of:
            IMSlider(value: .constant(0.5), in: 0...1, label: "Volume")
        )
        XCTAssertEqual(elements.map { $0.object is UISlider }, [true], "\(elements.map(\.label))")
    }

    // MARK: - Stepper

    // The native stepper is a UIKit `UIStepper` that, like the slider,
    // reports its name, value and adjustable trait only while an assistive
    // technology runs, so hostless it is one element with none of them.
    // These pin what the row adds around it, and that a custom label takes
    // `accessibilityLabel:`.

    /// A custom label hidden from VoiceOver adds no element: the row is the
    /// stepper alone, which `accessibilityLabel` names.
    func testHiddenCustomLabelLeavesTheStepperAlone() {
        let elements = accessibilityElements(of:
            IMStepper(value: .constant(2), in: 1...9, accessibilityLabel: "Kenya Gatomboya, 500 g") {
                HStack {
                    Image(systemName: "bag")
                    Text("Kenya Gatomboya")
                }
                .accessibilityHidden(true)
            }
        )
        XCTAssertEqual(elements.map { $0.object is UIStepper }, [true], "\(elements.map(\.label))")
    }

    /// The string form's title stays a text element ahead of the stepper,
    /// which the title also names.
    func testStringStepperListsItsTitleThenTheStepper() {
        let elements = accessibilityElements(of:
            IMStepper("Guests", value: .constant(2), in: 1...12)
        )
        XCTAssertEqual(elements.map { $0.object is UIStepper }, [false, true], "\(elements.map(\.label))")
        XCTAssertEqual(elements.first?.label, "Guests")
    }

    // MARK: - Icon button

    /// The text form is one button VoiceOver names by `accessibilityLabel`,
    /// not by the text it shows.
    func testTextIconButtonSpeaksItsNameNotItsText() {
        let elements = accessibilityElements(of:
            IMIconButton(label: "1.25×", accessibilityLabel: "Playback speed, 1.25 times") {}
        )
        XCTAssertEqual(elements.map(\.label), ["Playback speed, 1.25 times"])
        XCTAssertEqual(elements.first?.traits.contains(.button), true)
    }

    /// The on state reads as the system's button-style toggle does: a
    /// toggle button whose value is its state. Without it the button is a
    /// plain button.
    func testIconButtonOnStateReadsAsAToggle() {
        for isOn in [true, false] {
            let button = accessibilityElements(of:
                IMIconButton(systemImage: "moon.zzz", isOn: isOn, accessibilityLabel: "Sleep timer") {}
            )
            let toggle = accessibilityElements(of:
                Toggle("Sleep timer", isOn: .constant(isOn)).toggleStyle(.button)
            )
            XCTAssertEqual(button.map(\.label), ["Sleep timer"])
            XCTAssertEqual(button.first?.value, isOn ? "1" : "0")
            XCTAssertEqual(button.first?.traits, toggle.first?.traits, "isOn: \(isOn)")
            XCTAssertEqual(button.first?.value, toggle.first?.value, "isOn: \(isOn)")
        }
        let plain = accessibilityElements(of:
            IMIconButton(systemImage: "play.fill", accessibilityLabel: "Play") {}
        )
        XCTAssertEqual(plain.first?.traits.contains(.toggleButton), false)
        XCTAssertNil(plain.first?.value)
    }

    // MARK: - Held row

    /// A held row that reorders and swipes offers one list: the spotlight's
    /// tiles in tile order, named by their accessibility labels, then Move
    /// Up and Move Down, then the swipe actions in array order.
    func testHeldReorderableSwipeableRowOffersTilesThenMovesThenSwipes() throws {
        let order = ["Play", "Add to Queue", "Move Up", "Move Down", "Archive", "Remove"]
        let host = hosted(
            IMReorderableRowList(.constant(["One", "Two", "Three"]), id: \.self, actions: { _ in
                [
                    IMSwipeAction("Archive", systemImage: "archivebox") {},
                    IMSwipeAction("Remove", systemImage: "minus.circle", role: .destructive) {},
                ]
            }) { title in
                Text(title).imHoldable(title)
            }
            .frame(height: 300)
            .imSpotlight(item: .constant(String?.none)) { Text($0) } actions: { _ in
                IMActionGridRow(
                    IMActionGridButton(systemImage: "play.fill", title: "Play") {},
                    IMActionGridButton(systemImage: "text.badge.plus", title: "Queue", accessibilityLabel: "Add to Queue") {}
                )
            }
        )
        let names = { (elements: [Element]) in
            elements.first { $0.label == "Two" }?.object.accessibilityCustomActions?.map(\.name)
        }
        let elements = accessibilityElements(in: host) { names($0) == order }
        XCTAssertEqual(names(elements), order)
    }

    /// With scrolling off the list is a page's content, and its rows offer
    /// the same moves, each left off at its end, before the swipe actions;
    /// Move Down on the first row writes the new order back.
    func testPageFormRowOffersMovesThatWriteBack() throws {
        let box = ChoiceBox(["One", "Two", "Three"])
        let host = hosted(
            IMReorderableRowList(Binding(get: { box.value }, set: { box.value = $0 }), id: \.self, actions: { _ in
                [IMSwipeAction("Remove", systemImage: "minus.circle", role: .destructive) {}]
            }) { title in
                Text(title)
            }
            .scrollDisabled(true)
        )
        let names = { (elements: [Element], label: String) in
            elements.first { $0.label == label }?.object.accessibilityCustomActions?.map(\.name)
        }
        let elements = accessibilityElements(in: host) { names($0, "Three") != nil }
        XCTAssertEqual(names(elements, "One"), ["Move Down", "Remove"])
        XCTAssertEqual(names(elements, "Two"), ["Move Up", "Move Down", "Remove"])
        XCTAssertEqual(names(elements, "Three"), ["Move Up", "Remove"])

        let moveDown = try XCTUnwrap(
            elements.first { $0.label == "One" }?.object.accessibilityCustomActions?.first { $0.name == "Move Down" }
        )
        XCTAssertTrue(perform(moveDown))
        XCTAssertEqual(box.value, ["Two", "One", "Three"])
    }

    // MARK: - Support

    private static let banner = IMBanner.Item(
        title: "Your code is 482 913",
        message: "Tap to fill it in",
        duration: .seconds(60)
    )

    /// June 2025 in the pinned calendar and locale, so day labels read
    /// “Wednesday, June 18, 2025”.
    private static func calendar(
        selection: Date? = nil,
        markers: @escaping (Date) -> Int = { _ in 0 },
        onLongPress: ((Date) -> Void)? = nil
    ) -> some View {
        let month = SnapshotClock.date(2025, 6, 10)
        return IMCalendar(
            month: month, selection: .constant(selection ?? month),
            markers: markers, onLongPress: onLongPress
        )
            .environment(\.calendar, SnapshotClock.calendar)
            .environment(\.locale, SnapshotClock.locale)
    }

    /// The button elements of an `.imRow` date picker, rendered in `locale`
    /// with the pinned calendar and time zone.
    private func datePickerPills<V: View>(
        of picker: V,
        locale: Locale = SnapshotClock.locale,
        calendar base: Calendar = SnapshotClock.calendar,
        timeZone: TimeZone = SnapshotClock.timeZone
    ) -> [Element] {
        var calendar = base
        calendar.locale = locale
        return accessibilityElements(of:
            picker
                .datePickerStyle(.imRow)
                .environment(\.locale, locale)
                .environment(\.calendar, calendar)
                .environment(\.timeZone, timeZone)
        ).filter { $0.traits.contains(.button) }
    }

    /// "One" … "Four" as `Text` cards, bound to `index`.
    private static func boundStack(index: Binding<Int>, wraps: Bool = false) -> some View {
        IMCardStack(["One", "Two", "Three", "Four"], id: \.self, currentIndex: index, wraps: wraps) { Text($0) }
            .frame(width: 200, height: 200)
    }

    /// "One", "Two", "Three" as `Text` cards in an event stack whose swipes
    /// are named "Pass" (left) and "Like" (right).
    private static func namedStack(
        onSwipe: @escaping (String, IMCardStackSwipeDirection) -> Void
    ) -> some View {
        IMCardStack(
            ["One", "Two", "Three"], id: \.self,
            accessibilityLeftAction: "Pass", accessibilityRightAction: "Like",
            onSwipe: onSwipe
        ) { Text($0) }
            .frame(width: 200, height: 200)
    }

    /// A sheet of "Draft", presented while `box` holds `true` and guarded
    /// by `hasChanges`.
    private static func draftSheet(_ box: ChoiceBox<Bool>, hasChanges: Bool) -> some View {
        Color.clear.imSheet(isPresented: Binding(get: { box.value }, set: { box.value = $0 })) {
            Text("Draft")
                .imDiscardGuard(hasChanges)
        }
    }

    /// Performs the escape gesture on the sheet in `host`. The sheet's escape
    /// action sits on its tap-outside catcher, the one element with no
    /// label. Hostless, escape from the "Draft" element or the hosting view
    /// doesn't walk to it (UIKit's accessibility runs only under an
    /// assistive technology), so the gesture goes to the catcher itself.
    private func escape(in host: UIViewController) throws {
        let elements = accessibilityElements(in: host)
        XCTAssertTrue(elements.contains { $0.label == "Draft" })
        let catcher = try XCTUnwrap(elements.first { $0.label == nil })
        XCTAssertTrue(catcher.object.accessibilityPerformEscape())
    }

    /// Escapes the sheet in `host` and returns its elements once the
    /// "Discard Changes?" prompt is listed.
    private func promptAfterEscape(in host: UIViewController) throws -> [Element] {
        try escape(in: host)
        return accessibilityElements(in: host) { elements in
            elements.contains { $0.label == "Discard Changes?" }
        }
    }

    /// Re-renders `host` until its elements satisfy `condition`, for up to
    /// two seconds, and returns the last elements read: a presentation that
    /// state drives lands on a later update.
    private func accessibilityElements(
        in host: UIViewController,
        until condition: ([Element]) -> Bool
    ) -> [Element] {
        let deadline = Date.now.addingTimeInterval(2)
        var elements = accessibilityElements(in: host)
        while !condition(elements), Date.now < deadline {
            RunLoop.main.run(until: Date.now.addingTimeInterval(0.05))
            render(host)
            elements = accessibilityElements(in: host)
        }
        return elements
    }

    /// The names of an element's custom actions.
    private func actionNames(of element: Element) -> Set<String> {
        Set(element.object.accessibilityCustomActions?.map(\.name) ?? [])
    }

    /// Runs a custom action the way VoiceOver does.
    private func perform(_ action: UIAccessibilityCustomAction) -> Bool {
        if let handler = action.actionHandler { return handler(action) }
        guard let target = action.target as? NSObject else { return false }
        _ = target.perform(action.selector, with: action)
        return true
    }

    /// The presented banner, held outside the view so a test can read what
    /// the banner's binding was last set to.
    private final class BannerBox {
        var item: IMBanner.Item?
        init(_ item: IMBanner.Item?) { self.item = item }
    }

    /// A selection held outside the view so a test can read what the
    /// binding was last set to.
    private final class ChoiceBox<Value> {
        var value: Value
        init(_ value: Value) { self.value = value }
    }

    private struct Element {
        let label: String?
        let value: String?
        let traits: UIAccessibilityTraits
        let object: NSObject
    }

    /// Every element VoiceOver can land on in `view`, in order, hosted by
    /// `hosted(_:)`.
    private func accessibilityElements<V: View>(of view: V) -> [Element] {
        accessibilityElements(in: hosted(view))
    }

    /// Hosts `view` and renders it once in swift-snapshot-testing's off-screen
    /// window — the tests run hostless, and the text fields' UIKit bridge
    /// needs a window. The host stays live, so a test can act on it and read
    /// its elements again.
    private func hosted<V: View>(_ view: V) -> UIViewController {
        let host = UIHostingController(rootView:
            view.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        )
        render(host)
        return host
    }

    /// Renders `host` once in swift-snapshot-testing's off-screen window.
    private func render(_ host: UIViewController) {
        let rendered = expectation(description: "rendered")
        Snapshotting<UIViewController, UIImage>
            .image(on: SnapshotDevice.config)
            .snapshot(host)
            .run { _ in rendered.fulfill() }
        wait(for: [rendered], timeout: 10)
    }

    /// Collects every element VoiceOver can land on in `host`, in order.
    private func accessibilityElements(in host: UIViewController) -> [Element] {
        var elements: [Element] = []
        func collect(_ object: NSObject) {
            // UIKit's own text-field accessibility loads only while an
            // assistive technology runs, so a hostless test sees the label
            // the bridge sets and the field's text, not a live element.
            if let field = object as? UITextField {
                elements.append(Element(
                    label: field.accessibilityLabel,
                    value: field.text,
                    traits: field.accessibilityTraits,
                    object: field
                ))
                return
            }
            // UIKit's slider and stepper accessibility loads only under an
            // assistive technology too, so a hostless slider or stepper is
            // listed with no label or value.
            if object.isAccessibilityElement || object is UISlider || object is UIStepper {
                elements.append(Element(
                    label: object.accessibilityLabel,
                    value: object.accessibilityValue,
                    traits: object.accessibilityTraits,
                    object: object
                ))
                return
            }
            if let children = object.accessibilityElements as? [NSObject] {
                children.forEach(collect)
            } else if let view = object as? UIView {
                view.subviews.forEach(collect)
            }
        }
        collect(host.view)
        return elements
    }
}
