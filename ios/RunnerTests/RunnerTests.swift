import Flutter
import StoreKitTest
import XCTest
@testable import xplayer_storekit

private final class InMemoryCloudBacking: CloudKeyValueBacking {
    private var storage: [String: Any] = [:]

    func data(forKey key: String) -> Data? { storage[key] as? Data }
    func dictionary(forKey key: String) -> [String: Any]? { storage[key] as? [String: Any] }
    func set(_ value: Any?, forKey key: String) { storage[key] = value }
    func removeObject(forKey key: String) { storage.removeValue(forKey: key) }
    @discardableResult func synchronize() -> Bool { true }
}

@available(iOS 15, *)
@MainActor
final class RunnerTests: XCTestCase {
    private let prefix = "com.tntlikely.xplayer.pro."

    func testLegacyProductionVersionComparison() {
        XCTAssertTrue(XPlayerStorePlugin.isPre280ProductionVersion("1"))
        XCTAssertTrue(XPlayerStorePlugin.isPre280ProductionVersion("66"))
        XCTAssertFalse(XPlayerStorePlugin.isPre280ProductionVersion("67"))
        XCTAssertFalse(XPlayerStorePlugin.isPre280ProductionVersion("0"))
        XCTAssertTrue(XPlayerStorePlugin.isPre280ProductionVersion("2.7.0"))
        XCTAssertTrue(XPlayerStorePlugin.isPre280ProductionVersion("2.7.9"))
        XCTAssertFalse(XPlayerStorePlugin.isPre280ProductionVersion("2.8.0"))
        XCTAssertFalse(XPlayerStorePlugin.isPre280ProductionVersion("3.0.0"))
        XCTAssertFalse(XPlayerStorePlugin.isPre280ProductionVersion(""))
        XCTAssertFalse(XPlayerStorePlugin.isPre280ProductionVersion("invalid"))
    }

    func testCloudPluginLifecycleAndAccountChecks() async throws {
        let backing = InMemoryCloudBacking()
        var signedIn = false
        let cloud = XPlayerCloudPlugin(
            backing: backing,
            signedIn: { signedIn },
            isSimulator: false,
            notifyChanges: {}
        )
        func invoke(_ method: String, _ args: Any? = nil) async throws -> Any? {
            try await withCheckedThrowingContinuation { continuation in
                cloud.handle(FlutterMethodCall(methodName: method, arguments: args)) { value in
                    if let error = value as? FlutterError {
                        continuation.resume(throwing: NSError(domain: error.code, code: 1))
                    } else {
                        continuation.resume(returning: value)
                    }
                }
            }
        }

        let initial = try await invoke("status") as? [String: Any]
        XCTAssertEqual(initial?["signedIn"] as? Bool, false)
        do {
            _ = try await invoke("push", [
                "payload": FlutterStandardTypedData(bytes: Data([1, 2, 3])),
                "meta": ["deviceName": "iPhone", "updatedAt": 100],
            ])
            XCTFail("Expected no_account")
        } catch let err as NSError {
            XCTAssertEqual(err.domain, "no_account")
        }

        signedIn = true
        let payload = Data("{\"version\":1}".utf8)
        let pushed = try await invoke("push", [
            "payload": FlutterStandardTypedData(bytes: payload),
            "meta": ["deviceName": "iPhone 17 Pro", "updatedAt": 123456, "playlistsCount": 2],
        ]) as? [String: Any]
        XCTAssertEqual((pushed?["meta"] as? [String: Any])?["deviceName"] as? String, "iPhone 17 Pro")

        let pulled = try await invoke("pull") as? [String: Any]
        let pulledBytes = (pulled?["payload"] as? FlutterStandardTypedData)?.data
        XCTAssertEqual(pulledBytes, payload)

        let cleared = try await invoke("clear") as? [String: Any]
        XCTAssertNil(cleared?["meta"])
    }

    func testStoreKitMembershipLifecycle() async throws {
        let url = try XCTUnwrap(Bundle(for: Self.self).url(forResource: "XPlayerPro", withExtension: "storekit"))
        let session = try SKTestSession(contentsOf: url)
        session.resetToDefaultState()
        session.clearTransactions()
        session.disableDialogs = true
        session.storefront = "USA"
        defer {
            session.clearTransactions()
            session.disableDialogs = false
            session.storefront = "CHN"
        }

        let store = XPlayerStorePlugin(notifyChanges: {})
        func call(_ method: String, _ args: String? = nil) async throws -> Any? {
            try await withCheckedThrowingContinuation { continuation in
                store.handle(FlutterMethodCall(methodName: method, arguments: args)) { value in
                    if let error = value as? FlutterError {
                        continuation.resume(throwing: NSError(domain: error.code, code: 1))
                    } else { continuation.resume(returning: value) }
                }
            }
        }
        func waitFor(_ plans: [String], line: UInt = #line) async throws {
            let target = Set(plans.map { prefix + $0 })
            var current: Set<String> = []
            for _ in 0..<40 {
                let data = try await call("state") as? [String: Any]
                current = Set(data?["active"] as? [String] ?? [])
                if current == target { return }
                try await Task.sleep(nanoseconds: 200_000_000)
            }
            XCTAssertEqual(current, target, line: line)
        }

        let products = try await call("products") as? [String: String]
        XCTAssertEqual(Set(products?.keys.map { $0 } ?? []), Set(["monthly", "yearly", "lifetime"].map { prefix + $0 }))
        try await waitFor([])
        let monthly = try await call("buy", prefix + "monthly") as? String
        XCTAssertEqual(monthly, "purchased")
        try await waitFor(["monthly"])
        let monthlyTx = try XCTUnwrap(session.allTransactions().first { $0.productIdentifier == prefix + "monthly" })
        try session.disableAutoRenewForTransaction(identifier: monthlyTx.identifier)
        try session.expireSubscription(productIdentifier: prefix + "monthly")
        try await waitFor([])

        let yearly = try await call("buy", prefix + "yearly") as? String
        XCTAssertEqual(yearly, "purchased")
        try await waitFor(["yearly"])
        let lifetime = try await call("buy", prefix + "lifetime") as? String
        XCTAssertEqual(lifetime, "purchased")
        try await waitFor(["yearly", "lifetime"])
        let restored = try await call("restore") as? [String: Any]
        XCTAssertTrue((restored?["active"] as? [String] ?? []).contains(prefix + "lifetime"))

        let yearlyTx = try XCTUnwrap(session.allTransactions().first { $0.productIdentifier == prefix + "yearly" })
        try session.disableAutoRenewForTransaction(identifier: yearlyTx.identifier)
        try session.expireSubscription(productIdentifier: prefix + "yearly")
        try await waitFor(["lifetime"])
        let transaction = try XCTUnwrap(session.allTransactions().first { $0.productIdentifier == prefix + "lifetime" })
        try session.refundTransaction(identifier: transaction.identifier)
        try await waitFor([])
    }
}
