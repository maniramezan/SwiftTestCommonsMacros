# Test your first expansion

Write a test for a macro that returns its argument, then inspect a deliberate mismatch.

## Create the test fixture

In a test target that links SwiftTestCommonsMacros and the imported SwiftSyntax products,
add the following code. Defining the macro here lets you test it without a compiler plugin.

```swift
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros
import SwiftTestCommonsMacros
import Testing

private struct IdentityMacro: ExpressionMacro {
    static func expansion(of node: some FreestandingMacroExpansionSyntax, in context: some MacroExpansionContext) throws
        -> ExprSyntax
    {
        guard let argument = node.arguments.first else {
            throw MacroExpansionErrorMessage("Expected an argument")
        }
        return argument.expression
    }
}

@Test func expandsExpression() {
    assertMacroExpansion("#identity(42)", expandedSource: "42", macros: ["identity": IdentityMacro.self])
}
```

## Read a failure

Run `swift test`. The test should pass. Change the expected output to `"43"` and run it again.
The issue at the assertion shows the expected line prefixed with a minus and the actual
line prefixed with a plus. Restore `"42"` before continuing.

## Request a conformance

Add this extension macro and test to the same file. Use the `macroSpecs:` overload
to supply the protocols that the compiler would request. An empty list would
produce no extension, so checking the extension verifies the request reached the macro.

```swift
private struct ConformanceMacro: ExtensionMacro {
    static func expansion(
        of node: AttributeSyntax,
        attachedTo declaration: some DeclGroupSyntax,
        providingExtensionsOf type: some TypeSyntaxProtocol,
        conformingTo protocols: [TypeSyntax],
        in context: some MacroExpansionContext
    ) throws -> [ExtensionDeclSyntax] {
        try protocols.map { try ExtensionDeclSyntax("extension \(type): \($0) {}") }
    }
}

@Test func passesRequestedConformances() {
    assertMacroExpansion(
        "@Conform struct Sample {}",
        expandedSource: """
            struct Sample {}

            extension Sample: Equatable {
            }
            """,
        macroSpecs: ["Conform": MacroSpec(type: ConformanceMacro.self, conformances: ["Equatable"])]
    )
}
```

Run `swift test` again. Both tests should pass. Continue with <doc:CheckFixIts>.
