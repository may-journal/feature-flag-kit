import FeatureFlagKit

/// One flag forced to one value, spelled by the core's `FlagEncoding`.
public struct FlagOverride: Sendable, Equatable {
    /// The launch arguments that force the flag: `-flag.<name>` and its value.
    public let arguments: [String]
    /// The environment variable that forces the flag: `FLAG_<NAME>` and its value.
    public let environment: [String: String]

    /// Forces `flag` to `value`, so a call reads `.set(AppFlags.onThisDay, true)`.
    public static func set<Value: FlagValue>(_ flag: Flag<Value>, _ value: Value) -> FlagOverride {
        FlagOverride(
            arguments: FlagEncoding.arguments(flag, value),
            environment: FlagEncoding.environment(flag, value))
    }
}

/// Turns flag overrides into what a launch carries.
///
/// ```swift
/// // Add FeatureFlagKitTesting to test targets only; it alone imports XCTest. Give each unit
/// // test a fresh store, with toggles held in memory, and force a flag as a launch would.
/// let flags = FlagStore.isolated(
///     arguments: FlagLaunch.arguments(.set(AppFlags.onThisDay, true)))
/// let fromEnvironment = FlagStore.isolated(
///     environment: FlagLaunch.environment(.set(AppFlags.onThisDay, true)))
///
/// // A launch overwrites its arguments, so append the overrides to the test's own.
/// // overrideFlags and overrideFlagsInEnvironment keep what is already set.
/// let app = XCUIApplication()
/// app.launchArguments = ["-uiTesting"]
/// app.overrideFlags(.set(AppFlags.onThisDay, true), .set(AppFlags.gridColumns, 4))
/// app.overrideFlagsInEnvironment(.set(AppFlags.onThisDay, true))
/// app.launch()
///
/// // With apple-ui-testing-library, concatenate before the launch.
/// session.launch(
///     arguments: ["-uiTesting"] + FlagLaunch.arguments(.set(AppFlags.onThisDay, true)))
/// ```
public enum FlagLaunch {
    /// The launch arguments for every override, to append to a launch's own.
    public static func arguments(_ overrides: FlagOverride...) -> [String] {
        arguments(overrides)
    }

    /// The launch arguments for every override, to append to a launch's own.
    public static func arguments(_ overrides: [FlagOverride]) -> [String] {
        overrides.flatMap(\.arguments)
    }

    /// The environment for every override, to merge into a launch's own.
    public static func environment(_ overrides: FlagOverride...) -> [String: String] {
        environment(overrides)
    }

    /// The environment for every override, to merge into a launch's own.
    /// A later override of the same flag wins, as it does in the arguments.
    public static func environment(_ overrides: [FlagOverride]) -> [String: String] {
        overrides.reduce(into: [:]) { environment, override in
            environment.merge(override.environment) { _, later in later }
        }
    }
}
