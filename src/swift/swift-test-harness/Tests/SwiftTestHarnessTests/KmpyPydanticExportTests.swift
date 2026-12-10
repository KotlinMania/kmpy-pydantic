import Testing
import KmpyPydantic

@Suite("KmpyPydantic Swift Export Tests")
struct KmpyPydanticExportTests {
    @Test("Alias and case helpers work via Swift Export")
    func testAliasHelpers() {
        #expect(KmpyPydantic.pyAliasName(rawName: "at_type") == "@type")
        #expect(KmpyPydantic.pyAliasName(rawName: "from_") == "from")
        #expect(KmpyPydantic.pyAliasName(rawName: "reply_to_id") == "replyToId")
        #expect(KmpyPydantic.pyToPascal(name: "reply_to_id") == "ReplyToId")
    }
}
