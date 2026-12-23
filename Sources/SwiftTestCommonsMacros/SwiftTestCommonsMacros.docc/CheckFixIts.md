# Verify a diagnostic and select a fix-it

Check the difference between the value a macro expands to and the edit a developer can apply.

## Emit a warning with two edits

In a new test file, import the test adapter and SwiftSyntax products including SwiftDiagnostics.
The macro expands to `0` and offers two alternative replacements for the same invocation.

```swift
import SwiftDiagnostics
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros
import SwiftTestCommonsMacros
import Testing

private struct ReplacementMessage: DiagnosticMessage, FixItMessage, NoteMessage {
    let message: String
    var severity: DiagnosticSeverity { .warning }
    var diagnosticID: MessageID { MessageID(domain: "Example", id: message) }
    var fixItID: MessageID { diagnosticID }
    var noteID: MessageID { diagnosticID }
}

private struct ReplacementMacro: ExpressionMacro {
    static func expansion(of node: some FreestandingMacroExpansionSyntax, in context: some MacroExpansionContext) throws
        -> ExprSyntax
    {
        let replacements = ["1", "2"].map { value in
            FixIt(
                message: ReplacementMessage(message: "Use \(value)"),
                changes: [
                    .replace(oldNode: Syntax(node), newNode: Syntax(ExprSyntax(stringLiteral: value)))
                ])
        }
        context.diagnose(
            Diagnostic(
                node: node, message: ReplacementMessage(message: "Replace invocation"),
                notes: [Note(node: Syntax(node), message: ReplacementMessage(message: "Choose a literal"))],
                fixIts: replacements))
        return "0"
    }
}
```

## Select the second edit

Add this test below the macro. Line and column start at one in the input string.
The diagnostic lists both options, while `applyFixIts` selects just one by message.

```swift
@Test func checksDiagnosticNoteAndSelectedFixIt() {
    assertMacroExpansion(
        "#replace()",
        expandedSource: "0",
        diagnostics: [
            DiagnosticSpec(
                message: "Replace invocation", line: 1, column: 1, severity: .warning,
                notes: [NoteSpec(message: "Choose a literal", line: 1, column: 1)],
                fixIts: [FixItSpec(message: "Use 1"), FixItSpec(message: "Use 2")])
        ],
        macros: ["replace": ReplacementMacro.self],
        applyFixIts: ["Use 2"],
        fixedSource: "2"
    )
}
```

Run `swift test`. To exercise the first edit, change `applyFixIts` to `["Use 1"]`
and `fixedSource` to `"1"`. Keep `expandedSource` at `"0"` because the edit
applies to the original invocation. Run the test again to verify both choices independently.
