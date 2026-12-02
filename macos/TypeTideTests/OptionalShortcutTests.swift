import XCTest
@testable import TypeTide

final class OptionalShortcutTests: XCTestCase {
    private let read = KeyboardShortcutPreference(keyCode: 2, modifiers: [.option])
    private let rewrite = KeyboardShortcutPreference(keyCode: 15, modifiers: [.option])
    private let rewriteOnly = KeyboardShortcutPreference(keyCode: 13, modifiers: [.option])

    func testNullableStorageRoundTripsClearedShortcut() throws {
        let data = try JSONEncoder().encode(StoredShortcutPreference(shortcut: nil))
        XCTAssertNil(StoredShortcutPreference.decode(data, defaultValue: read))
    }

    func testStorageMigratesLegacyDirectEncoding() throws {
        let legacy = try JSONEncoder().encode(read)
        XCTAssertEqual(StoredShortcutPreference.decode(legacy, defaultValue: rewrite), read)
    }

    func testOneRegisteredShortcutIsReady() {
        XCTAssertTrue(ShortcutConfiguration.isReady(
            shortcuts: [read, nil, rewriteOnly],
            statuses: [.registered, .notConfigured, .registered]
        ))
        XCTAssertFalse(ShortcutConfiguration.isReady(
            shortcuts: [nil, nil, nil],
            statuses: [.notConfigured, .notConfigured, .notConfigured]
        ))
        XCTAssertFalse(ShortcutConfiguration.isReady(
            shortcuts: [read, nil, rewriteOnly],
            statuses: [.registered, .notConfigured, .unavailable(-1)]
        ))
    }

    func testThreeConfiguredShortcutsMustBeUnique() {
        XCTAssertTrue(ShortcutConfiguration.hasDuplicate([read, read, rewriteOnly]))
        XCTAssertTrue(ShortcutConfiguration.hasDuplicate([read, rewrite, read]))
        XCTAssertFalse(ShortcutConfiguration.hasDuplicate([read, rewrite, rewriteOnly]))
        XCTAssertFalse(ShortcutConfiguration.hasDuplicate([read, nil, rewriteOnly]))
        XCTAssertFalse(ShortcutConfiguration.hasDuplicate([nil, nil, nil]))
    }

    func testShortcutEventDebouncerCoalescesOnlyRapidRepeatsOfSameShortcut() {
        var debouncer = ShortcutEventDebouncer(minimumIntervalNanoseconds: 300)

        XCTAssertTrue(debouncer.shouldHandle(id: 2, nowNanoseconds: 1_000))
        XCTAssertFalse(debouncer.shouldHandle(id: 2, nowNanoseconds: 1_200))
        XCTAssertTrue(debouncer.shouldHandle(id: 1, nowNanoseconds: 1_200))
        XCTAssertTrue(debouncer.shouldHandle(id: 2, nowNanoseconds: 1_500))
    }
}
