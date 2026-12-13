import FeatureFlagKit
import SwiftUI

/// Reads a flag in a view from the environment's `flagStore`, redrawing on each toggle change.
/// `$name` binds the user's own toggle, never an override, so Settings shows what it saved.
///
/// ```swift
/// @FlagState(AppFlags.onThisDay) private var onThisDay
///
/// // The view redraws when the toggle changes, from any store over the same settings, and a
/// // child redraws when its parent changes. $child binds the child's own setting, so Settings
/// // shows it even while the parent is off. Set `.environment(\.flagStore, .isolated())` to
/// // give a preview or test its own store.
/// if onThisDay { OnThisDayRow() }
/// Toggle("On This Day", isOn: $onThisDay)   // writes the user's toggle
///
/// // The wrapper says whether the flag ships in this build, so Settings can hide the toggle.
/// if _onThisDay.isAvailable {
///     Toggle("On This Day", isOn: $onThisDay)
/// }
/// ```
@MainActor @propertyWrapper
public struct FlagState<Value: FlagValue>: @MainActor DynamicProperty {
    private var watched: WatchedFlagStore
    private let definition: Flag<Value>

    /// Reads `definition`, the flag the app defined once in its catalog. The store names a
    /// child as changed when its parent changes, so a child redraws then too.
    public init(_ definition: Flag<Value>) {
        self.definition = definition
        watched = WatchedFlagStore(name: definition.name)
    }

    /// The flag's value, from the first layer that sets it, and off while its parent is off.
    public var wrappedValue: Value {
        watched.store[definition]
    }

    /// A binding to the user's own toggle, which an override or an off parent still beats.
    public var projectedValue: Binding<Value> {
        watched.store.userBinding(for: definition)
    }

    /// Whether the flag ships in this build, so the app's Settings shows its toggle only then.
    /// Read it through the wrapper itself, as `_onThisDay.isAvailable`.
    public var isAvailable: Bool {
        watched.store.isAvailable(definition)
    }
}
