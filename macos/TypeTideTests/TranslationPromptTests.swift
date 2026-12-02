import XCTest
@testable import TypeTide

final class TranslationPromptTests: XCTestCase {
    func testSystemPromptContainsDirectionAndNoExtraOutputRule() {
        let prompt = TranslationPrompt.system(target: .english, source: .chinese)

        XCTAssertTrue(prompt.contains("from Chinese into English"))
        XCTAssertTrue(prompt.contains("Output ONLY the result"))
        XCTAssertTrue(prompt.contains("professional tone"))
        XCTAssertTrue(prompt.contains("Keep the output concise"))
    }

    func testToneAndLengthApplyToTranslationAndSameLanguageRewrite() {
        let translated = TranslationPrompt.system(
            target: .french, source: .english, tone: .enthusiastic, length: .longer
        )
        let rewritten = TranslationPrompt.plain(
            "hello", target: .spanish, source: .spanish, operation: .rewrite,
            tone: .confident, length: .longer
        )

        XCTAssertTrue(translated.contains("into French"))
        XCTAssertTrue(translated.contains("enthusiastic tone"))
        XCTAssertTrue(translated.contains("more expansive phrasing"))
        XCTAssertTrue(rewritten.contains("Rewrite the following text in Spanish without translating it"))
        XCTAssertTrue(rewritten.contains("confident language"))
        XCTAssertTrue(rewritten.contains("more expansive phrasing"))
        XCTAssertTrue(rewritten.hasSuffix("hello"))
        XCTAssertFalse(rewritten.contains("Translate the following text"))
    }
}
