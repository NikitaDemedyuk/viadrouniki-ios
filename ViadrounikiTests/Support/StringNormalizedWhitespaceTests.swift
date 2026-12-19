import Testing

struct StringNormalizedWhitespaceTests {
    @Test func nonBreakingSpaceBecomesRegularSpace() {
        #expect("a\u{00A0}b".normalizingWhitespace == "a b")
    }

    @Test func narrowNonBreakingSpaceBecomesRegularSpace() {
        #expect("a\u{202F}b".normalizingWhitespace == "a b")
    }

    @Test func consecutiveSpacesAreNotCollapsed() {
        #expect("a\u{00A0}\u{202F}b".normalizingWhitespace == "a  b")
    }
}
