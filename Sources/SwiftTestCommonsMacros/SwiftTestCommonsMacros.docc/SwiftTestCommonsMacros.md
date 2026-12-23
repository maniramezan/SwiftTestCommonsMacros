# ``SwiftTestCommonsMacros``

Verify Swift macro expansions and diagnostics with Swift Testing.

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

## Topics

### Tutorials

- <doc:FirstExpansion>
- <doc:CheckFixIts>

### Macro and diagnostic specifications

- ``MacroSpec``
- ``DiagnosticSpec``
- ``NoteSpec``
- ``FixItSpec``
