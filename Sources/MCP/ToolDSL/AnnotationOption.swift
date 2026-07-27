// Copyright © Anthony DePasquale

/// Options for annotating MCP tool behavior.
///
/// Annotations provide hints about a tool's characteristics. They are used by MCP clients
/// to make decisions about tool execution (e.g., showing confirmation dialogs for
/// destructive tools).
///
/// When the `annotations` array is empty (the default), MCP implicit defaults apply:
/// - `readOnlyHint: false` – tool may modify state
/// - `destructiveHint: true` – tool may destroy data
/// - `idempotentHint: false` – repeated calls may have different effects
/// - `openWorldHint: true` – tool interacts with external systems
///
/// Example:
/// ```swift
/// @Tool
/// struct GetCalendars {
///     static let name = "get_calendars"
///     static let description = "Get all available calendars"
///     static let annotations: [AnnotationOption] = [.readOnly]
///     // ...
/// }
///
/// @Tool
/// struct DeleteEvent {
///     static let name = "delete_event"
///     static let description = "Delete a calendar event"
///     static let annotations: [AnnotationOption] = [.destructive, .idempotent, .title("Delete Event")]
///     // ...
/// }
///
/// @Tool
/// struct CreateEvent {
///     static let name = "create_event"
///     static let description = "Create a calendar event"
///     static let annotations: [AnnotationOption] = [.nonDestructive, .title("Create Event")]
///     // ...
/// }
/// ```
///
/// Prefer stating `.destructive` or `.nonDestructive` on any tool that is not
/// `.readOnly`. Omitting both leaves `destructiveHint` absent from the encoded
/// tool definition, so clients fall back to the implicit `true`.
public enum AnnotationOption: Sendable, Equatable {
    /// Tool only reads data, has no side effects.
    /// Automatically implies non-destructive and idempotent.
    case readOnly

    /// Tool can be safely called multiple times with the same result.
    case idempotent

    /// Tool does not interact with external systems (closed world).
    case closedWorld

    /// Tool modifies state but performs only additive updates.
    ///
    /// Sets `destructiveHint: false` explicitly. Use this for create and update
    /// tools: without it a non-read-only tool falls back to MCP's implicit
    /// `destructiveHint: true`, and clients that gate on the hint will ask the
    /// user to confirm every call.
    case nonDestructive

    /// Tool may perform destructive updates, such as deleting data.
    ///
    /// Sets `destructiveHint: true` explicitly. That matches MCP's implicit
    /// default, but stating it means the hint is present in the serialized tool
    /// definition instead of merely being inferred — which tool registries and
    /// review processes may require.
    case destructive

    /// Human-readable title for UI display.
    case title(String)
}

public extension AnnotationOption {
    /// Converts an array of `AnnotationOption` to `Tool.Annotations`.
    ///
    /// - Parameter options: The array of annotation options.
    /// - Returns: A configured `Tool.Annotations` instance.
    static func buildAnnotations(from options: [AnnotationOption]) -> Tool.Annotations {
        var annotations = Tool.Annotations()

        for option in options {
            switch option {
                case .readOnly:
                    annotations.readOnlyHint = true
                    annotations.destructiveHint = false
                    annotations.idempotentHint = true
                case .idempotent:
                    annotations.idempotentHint = true
                case .closedWorld:
                    annotations.openWorldHint = false
                case .nonDestructive:
                    annotations.destructiveHint = false
                case .destructive:
                    annotations.destructiveHint = true
                case let .title(t):
                    annotations.title = t
            }
        }

        return annotations
    }
}
