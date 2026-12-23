import SwiftDiagnostics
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

@Test func mismatchReportsDiffAtCaller() {
    let location = SourceLocation(fileID: #fileID, filePath: #filePath, line: 123, column: 7)
    withKnownIssue("Intentional expansion mismatch") {
        assertMacroExpansion(
            "#identity(42)", expandedSource: "43", macros: ["identity": IdentityMacro.self], line: 123, column: 7)
    } matching: { issue in
        issue.sourceLocation == location
            && issue.comments.contains {
                $0.rawValue.contains("42") && $0.rawValue.contains("43")
            }
    }
}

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
