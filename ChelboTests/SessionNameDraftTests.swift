import Testing
@testable import Chelbo

struct SessionNameDraftTests {
    @Test(arguments: ["", "   ", "\n\t"])
    func blankNameIsRequired(name: String) {
        #expect(SessionNameDraft(name: name).issue == .nameRequired)
    }

    @Test(arguments: ["Work", "work", "  WORK  "])
    func duplicateIsRefusedIgnoringCaseAndWhitespace(name: String) {
        #expect(SessionNameDraft(name: name, otherNames: ["Work"]).issue == .nameTaken)
    }

    @Test func uniqueNameIsValidAndTrimmed() {
        let draft = SessionNameDraft(name: " Home ", otherNames: ["Work"])
        #expect(draft.isValid)
        #expect(draft.trimmedName == "Home")
    }

    // The renamed session's own name is not among the others.
    @Test func caseOnlyRenameIsValid() {
        #expect(SessionNameDraft(name: "Work", otherNames: ["Home"]).isValid)
    }
}
