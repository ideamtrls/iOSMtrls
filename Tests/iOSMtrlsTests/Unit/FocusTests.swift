import Observation
import SnapshotTesting
import SwiftUI
import UIKit
import XCTest
@testable import iOSMtrls

/// `.imFocused(_:equals:)` ties a bridged text field's first responder to a
/// binding, like SwiftUI's `.focused(_:equals:)`: setting the binding focuses
/// the field it names, and the field beginning or ending editing writes the
/// binding back — so a form's Return can move to the next field.
@MainActor
final class FocusTests: XCTestCase {
    /// Setting the binding makes the field it names first responder, and
    /// moving it to another value moves focus to that field.
    func testSettingFocusMakesFieldFirstResponder() throws {
        let form = try HostedForm()
        XCTAssertFalse(form.name.isFirstResponder)
        XCTAssertFalse(form.email.isFirstResponder)

        form.model.focus = .name
        XCTAssertTrue(form.waitUntil { form.name.isFirstResponder }, "name focused")
        XCTAssertFalse(form.email.isFirstResponder)

        form.model.focus = .email
        XCTAssertTrue(form.waitUntil { form.email.isFirstResponder }, "email focused")
        XCTAssertFalse(form.name.isFirstResponder)
    }

    /// A field beginning editing writes its value into the binding; ending
    /// editing clears the binding while it still names that field.
    func testEditingUpdatesBinding() throws {
        let form = try HostedForm()

        XCTAssertTrue(form.email.becomeFirstResponder())
        XCTAssertEqual(form.model.focus, .email)

        XCTAssertTrue(form.email.resignFirstResponder())
        XCTAssertTrue(form.waitUntil { form.model.focus == nil }, "binding cleared")
    }

    /// Beginning writes at once; ending writes on the next main-actor turn,
    /// since UIKit also ends editing when a field leaves its window — as a
    /// sheet or an `if` removes it during a SwiftUI update, where a state
    /// write isn't allowed.
    func testEndingEditingWritesOnTheNextTurn() throws {
        let form = try HostedForm()
        XCTAssertTrue(form.name.becomeFirstResponder())
        XCTAssertEqual(form.model.focus, .name)

        XCTAssertTrue(form.name.resignFirstResponder())
        XCTAssertEqual(form.model.focus, .name, "not written during the resign")
        XCTAssertTrue(form.waitUntil { form.model.focus == nil }, "binding cleared")
    }

    /// The email field ends editing as the name field begins, so once the
    /// deferred end-editing write runs the binding still names the name field.
    func testHandoffEndsOnTheNewField() throws {
        let form = try HostedForm()
        XCTAssertTrue(form.email.becomeFirstResponder())
        XCTAssertEqual(form.model.focus, .email)

        XCTAssertTrue(form.name.becomeFirstResponder())
        XCTAssertEqual(form.model.focus, .name)
        form.settle()
        XCTAssertEqual(form.model.focus, .name)
        XCTAssertTrue(form.name.isFirstResponder)
    }

    /// A field that begins editing again before the deferred write runs keeps
    /// the binding — and its focus.
    func testRefocusingBeforeTheDeferredWriteKeepsTheBinding() throws {
        let form = try HostedForm()
        XCTAssertTrue(form.name.becomeFirstResponder())

        XCTAssertTrue(form.name.resignFirstResponder())
        XCTAssertTrue(form.name.becomeFirstResponder())
        form.settle()
        XCTAssertEqual(form.model.focus, .name)
        XCTAssertTrue(form.name.isFirstResponder)
    }

    /// Removing the focused field ends its editing; the binding clears once
    /// the deferred write runs, though the field is gone.
    func testRemovingTheFocusedFieldClearsTheBinding() throws {
        let form = try HostedForm()
        form.model.focus = .email
        XCTAssertTrue(form.waitUntil { form.email.isFirstResponder }, "email focused")

        form.model.showsEmail = false
        XCTAssertTrue(form.waitUntil { form.email.window == nil }, "email removed")
        XCTAssertTrue(form.waitUntil { form.model.focus == nil }, "binding cleared")
    }

    /// Clearing the binding resigns the focused field, which dismisses the
    /// keyboard — the way SwiftUI's focus state set to `nil` does.
    func testClearingFocusResignsTheField() throws {
        let form = try HostedForm()
        form.model.focus = .email
        XCTAssertTrue(form.waitUntil { form.email.isFirstResponder }, "email focused")

        form.model.focus = nil
        XCTAssertTrue(form.waitUntil { !form.email.isFirstResponder }, "email resigned")
        XCTAssertFalse(form.name.isFirstResponder)
    }

    /// A binding that names the field and then clears before the deferred
    /// focus runs wins: the field is not focused after all, and the binding
    /// stays clear.
    func testRequestThenClearBeforeTheDeferredFocusLeavesTheFieldAlone() throws {
        let form = try HostedForm()
        let binding = Bindable(form.model).focus
        let focus = IMFieldFocus(binding, equals: .name)
        form.model.focus = .name
        var lastFocused = false
        IMTextFieldBridge.applyFocusBinding(form.name, IMFieldFocus(binding, equals: .name), lastFocused: &lastFocused)

        form.model.focus = nil
        XCTAssertTrue(focus.namesNoField())
        form.settle()
        XCTAssertFalse(form.name.isFirstResponder)
        XCTAssertNil(form.model.focus)
    }

    /// A focus request that hasn't taken is not recorded as focused, so the
    /// next update can make it again.
    func testRequestIsNotRecordedUntilTheFieldBeginsEditing() throws {
        let form = try HostedForm()
        form.model.focus = .name
        var lastFocused = false
        IMTextFieldBridge.applyFocusBinding(
            form.name,
            IMFieldFocus(Bindable(form.model).focus, equals: .name),
            lastFocused: &lastFocused
        )
        XCTAssertFalse(lastFocused, "not recorded by the request")
        XCTAssertTrue(form.waitUntil { form.name.isFirstResponder }, "name focused")
    }

    /// Return on the first field can hand focus to the second through
    /// `onSubmit`, with the keyboard staying up.
    func testSubmitCanAdvanceFocus() throws {
        let form = try HostedForm()
        form.model.focus = .name
        XCTAssertTrue(form.waitUntil { form.name.isFirstResponder }, "name focused")

        _ = form.name.delegate?.textFieldShouldReturn?(form.name)
        XCTAssertTrue(form.waitUntil { form.email.isFirstResponder }, "email focused")
        XCTAssertEqual(form.model.focus, .email)
    }
}

// MARK: - Support

private enum Field: Hashable {
    case name, email
}

@MainActor @Observable
private final class FormModel {
    var name = ""
    var email = ""
    var showsEmail = true
    var focus: Field?
}

/// Two fields bound to one focus value; Return on the name field moves to
/// the email field.
private struct FormView: View {
    @Bindable var model: FormModel

    var body: some View {
        VStack(spacing: 0) {
            IMTextField(text: $model.name, placeholder: "Full name", returnKey: .next) {
                model.focus = .email
            }
            .imFocused($model.focus, equals: .name)

            if model.showsEmail {
                IMTextField(text: $model.email, placeholder: "Email", returnKey: .done)
                    .imFocused($model.focus, equals: .email)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
}

/// `FormView` hosted in a window that stays up for the whole test. The tests
/// run hostless — there's no `UIWindowScene` for `UIWindow(windowScene:)`,
/// and `UIWindow()` is deprecated — so, like `RowPaddingTests`, the window is
/// the off-screen one swift-snapshot-testing lays a view out in. The harness
/// takes the view out of it after rendering, so the host keeps hold of the
/// window and goes back in as its root: the `UITextField`s stay in a window
/// and can take first responder.
@MainActor
private final class HostedForm {
    let model = FormModel()
    let host: WindowKeepingHost<FormView>
    let window: UIWindow
    let name: UITextField
    let email: UITextField

    init() throws {
        host = WindowKeepingHost(rootView: FormView(model: model))
        let rendered = XCTestExpectation(description: "rendered")
        Snapshotting<UIViewController, UIImage>
            .image(on: SnapshotDevice.config)
            .snapshot(host)
            .run { _ in rendered.fulfill() }
        _ = XCTWaiter.wait(for: [rendered], timeout: 10)

        let window = try XCTUnwrap(host.window, "the snapshot harness never put the form in a window")
        self.window = window
        window.rootViewController = host
        host.view.layoutIfNeeded()

        let fields = host.view.subviews(of: UITextField.self)
        name = try XCTUnwrap(fields.first { $0.placeholder == "Full name" }, "name field")
        email = try XCTUnwrap(fields.first { $0.placeholder == "Email" }, "email field")
    }

    /// Pumps the run loop for a tenth of a second, so pending updates and the
    /// bridge's main-actor hops run.
    func settle() {
        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.1))
        host.view.layoutIfNeeded()
    }

    /// Pumps the run loop — SwiftUI's update, then the bridge's hop to
    /// change first responder — until `condition` holds or two seconds pass.
    func waitUntil(_ condition: () -> Bool) -> Bool {
        let deadline = Date(timeIntervalSinceNow: 2)
        while !condition(), Date() < deadline {
            RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01))
            host.view.layoutIfNeeded()
        }
        return condition()
    }
}

/// A hosting controller that remembers the window it last appeared in.
private final class WindowKeepingHost<Content: View>: UIHostingController<Content> {
    private(set) var window: UIWindow?

    override init(rootView: Content) {
        super.init(rootView: rootView)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        window = view.window
    }
}

private extension UIView {
    /// Every descendant of `type`, depth first.
    func subviews<T: UIView>(of type: T.Type) -> [T] {
        subviews.flatMap { subview -> [T] in
            if let match = subview as? T { return [match] }
            return subview.subviews(of: type)
        }
    }
}
