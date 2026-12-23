# SwiftTestCommonsMacros

Test SwiftSyntax macro expansions, diagnostics, notes, and fix-its with Swift Testing.
Failures appear in the test report with SwiftSyntax's diff and source location.

This companion to [SwiftTestCommons](https://github.com/maniramezan/SwiftTestCommons)
ships separately so macro authors can target macOS 13 or iOS 17 and other test
suites can use SwiftTestCommons without building SwiftSyntax.

[API reference and tutorials](https://maniramezan.github.io/SwiftTestCommonsMacros/)

## Installation and migration

Use Swift 6.2 or later and SwiftSyntax 600.0.0 up to, excluding, 700.0.0.
Once 0.3.0 is published, add the package to your dependencies.

```swift
.package(url: "https://github.com/maniramezan/SwiftTestCommonsMacros.git", .upToNextMinor(from: "0.3.0"))
```

Link the library and your macro implementation target into the test target.

```swift
.testTarget(
    name: "ExampleMacrosTests",
    dependencies: [
        "ExampleMacros",
        .product(name: "SwiftTestCommonsMacros", package: "SwiftTestCommonsMacros"),
    ]
)
```

When upgrading from 0.2.0, replace `SwiftMacroTestCommons` with
`SwiftTestCommonsMacros` in the repository URL, package identity, product name,
and Swift imports. Existing `assertMacroExpansion` calls still work.

## Check an expansion

For an expression macro that returns its argument, import the implementation
type from your macro target and register it by its invocation name without the hash.

```swift
import ExampleMacros
import SwiftTestCommonsMacros
import Testing

@Test func expandsIdentity() {
    assertMacroExpansion(
        "#identity(42)",
        expandedSource: "42",
        macros: ["identity": IdentityMacro.self]
    )
}
```

For attached macros that receive requested conformances, replace the
`macros:` argument with a specification for each macro.

```swift
macroSpecs: ["Conform": MacroSpec(type: ConformanceMacro.self, conformances: ["Equatable"])]
```

## Check diagnostics and fixes

Diagnostic positions are one-based within the input string. List the expected
fix-its in diagnostic order. Use their messages to select which edits to apply
to the original input. Pass `fixedSource` to check the result.

```swift
assertMacroExpansion(
    "#replace()",
    expandedSource: "0",
    diagnostics: [
        DiagnosticSpec(
            message: "Replace invocation",
            line: 1,
            column: 1,
            severity: .warning,
            notes: [NoteSpec(message: "Choose a literal", line: 1, column: 1)],
            fixIts: [FixItSpec(message: "Use 1"), FixItSpec(message: "Use 2")]
        )
    ],
    macros: ["replace": ReplacementMacro.self],
    applyFixIts: ["Use 2"],
    fixedSource: "2"
)
```

## Preserve failure locations

SwiftSyntax can report a mismatch at the assertion or at an individual
specification. A wrapper should capture its caller's location and forward it.
The simulated `testFileName` and `testModuleName` affect the expansion context.

```swift
func assertIdentity(
    _ source: String,
    expandsTo expected: String,
    fileID: StaticString = #fileID,
    filePath: StaticString = #filePath,
    line: UInt = #line,
    column: UInt = #column
) {
    assertMacroExpansion(
        source,
        expandedSource: expected,
        macros: ["identity": IdentityMacro.self],
        fileID: fileID,
        filePath: filePath,
        line: line,
        column: column
    )
}
```

## Local validation

```sh
swift build
swift test
swift format lint --strict --recursive Package.swift Sources Tests
```

One test intentionally records a known issue to verify the diff and caller location.
