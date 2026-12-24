import Foundation
import StoreKit
#if os(iOS)
import Flutter
#else
import FlutterMacOS
#endif

public protocol CloudKeyValueBacking: AnyObject {
    func data(forKey key: String) -> Data?
    func dictionary(forKey key: String) -> [String: Any]?
    func set(_ value: Any?, forKey key: String)
    func removeObject(forKey key: String)
    @discardableResult func synchronize() -> Bool
}

extension NSUbiquitousKeyValueStore: CloudKeyValueBacking {}
extension UserDefaults: CloudKeyValueBacking {}

public final class XPlayerCloudPlugin: NSObject, FlutterPlugin {
    private let payloadKey = "xplayer.sync.payload.v1"
    private let metaKey = "xplayer.sync.meta.v1"
    private let maxPayloadBytes = 900_000

    private let customBacking: CloudKeyValueBacking?
    private let customSignedIn: (() -> Bool)?
    private let forceSimulator: Bool?
    private let notifyChanges: () -> Void
    private var observer: NSObjectProtocol?

    public init(
        backing: CloudKeyValueBacking? = nil,
        signedIn: (() -> Bool)? = nil,
        isSimulator: Bool? = nil,
        notifyChanges: @escaping () -> Void
    ) {
        self.customBacking = backing
        self.customSignedIn = signedIn
        self.forceSimulator = isSimulator
        self.notifyChanges = notifyChanges
        super.init()
    }

    deinit {
        if let observer = observer {
            NotificationCenter.default.removeObserver(observer)
        }
    }

    public static func register(with registrar: FlutterPluginRegistrar) {
        #if os(iOS)
        let messenger = registrar.messenger()
        #else
        let messenger = registrar.messenger
        #endif
        let channel = FlutterMethodChannel(name: "xplayer/icloud", binaryMessenger: messenger)
        let instance = XPlayerCloudPlugin {
            DispatchQueue.main.async {
                channel.invokeMethod("changed", arguments: nil)
            }
        }
        registrar.addMethodCallDelegate(instance, channel: channel)
    }

    private var runningInSimulator: Bool {
        if let forced = forceSimulator { return forced }
        #if targetEnvironment(simulator)
        return true
        #else
        return false
        #endif
    }

    private func resolveStore() -> (backing: CloudKeyValueBacking, signedIn: Bool, simulatorFallback: Bool) {
        if let customBacking = customBacking {
            let signedIn = customSignedIn?() ?? true
            return (customBacking, signedIn, runningInSimulator)
        }
        let hasUbiquityToken = FileManager.default.ubiquityIdentityToken != nil
        if hasUbiquityToken {
            return (NSUbiquitousKeyValueStore.default, true, false)
        }
        if runningInSimulator {
            let suite = UserDefaults(suiteName: "com.tntlikely.xplayer.simulator.icloud") ?? .standard
            return (suite, true, true)
        }
        return (NSUbiquitousKeyValueStore.default, false, false)
    }

    private func startObservingIfNeeded() {
        guard observer == nil, customBacking == nil else { return }
        observer = NotificationCenter.default.addObserver(
            forName: NSUbiquitousKeyValueStore.didChangeExternallyNotification,
            object: NSUbiquitousKeyValueStore.default,
            queue: .main
        ) { [weak self] _ in
            self?.notifyChanges()
        }
    }

    private func statusPayload() -> [String: Any] {
        let resolved = resolveStore()
        _ = resolved.backing.synchronize()
        var out: [String: Any] = [
            "supported": true,
            "signedIn": resolved.signedIn,
            "simulator": resolved.simulatorFallback,
        ]
        if resolved.signedIn,
           resolved.backing.data(forKey: payloadKey) != nil,
           let meta = resolved.backing.dictionary(forKey: metaKey) {
            out["meta"] = meta
        }
        return out
    }

    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        startObservingIfNeeded()
        switch call.method {
        case "status":
            result(statusPayload())
        case "push":
            let resolved = resolveStore()
            guard resolved.signedIn else {
                result(FlutterError(code: "no_account", message: "iCloud account unavailable", details: nil))
                return
            }
            guard let args = call.arguments as? [String: Any],
                  let typed = args["payload"] as? FlutterStandardTypedData,
                  let meta = args["meta"] as? [String: Any] else {
                result(FlutterError(code: "invalid_args", message: "Expected payload and meta", details: nil))
                return
            }
            guard typed.data.count <= maxPayloadBytes else {
                result(FlutterError(code: "payload_too_large", message: "Sync snapshot exceeds iCloud key-value limit", details: nil))
                return
            }
            resolved.backing.set(typed.data, forKey: payloadKey)
            resolved.backing.set(meta, forKey: metaKey)
            _ = resolved.backing.synchronize()
            result(statusPayload())
        case "pull":
            let resolved = resolveStore()
            guard resolved.signedIn else {
                result(FlutterError(code: "no_account", message: "iCloud account unavailable", details: nil))
                return
            }
            _ = resolved.backing.synchronize()
            var out: [String: Any] = [:]
            if let bytes = resolved.backing.data(forKey: payloadKey) {
                out["payload"] = FlutterStandardTypedData(bytes: bytes)
            }
            if let meta = resolved.backing.dictionary(forKey: metaKey) {
                out["meta"] = meta
            }
            result(out)
        case "clear":
            let resolved = resolveStore()
            guard resolved.signedIn else {
                result(FlutterError(code: "no_account", message: "iCloud account unavailable", details: nil))
                return
            }
            resolved.backing.removeObject(forKey: payloadKey)
            resolved.backing.removeObject(forKey: metaKey)
            _ = resolved.backing.synchronize()
            result(statusPayload())
        default:
            result(FlutterMethodNotImplemented)
        }
    }
}

public final class XPlayerStorePlugin: NSObject, FlutterPlugin {
    private let notifyChanges: () -> Void
    private var updates: Task<Void, Never>?
    private let tiers: Set<String> = ["monthly", "yearly", "lifetime"]
    private let prefix = "com.tntlikely.xplayer.pro."

    init(notifyChanges: @escaping () -> Void) {
        self.notifyChanges = notifyChanges
    }

    public static func register(with registrar: FlutterPluginRegistrar) {
        #if os(iOS)
        let messenger = registrar.messenger()
        #else
        let messenger = registrar.messenger
        #endif
        let channel = FlutterMethodChannel(name: "xplayer/membership", binaryMessenger: messenger)
        let instance = XPlayerStorePlugin { channel.invokeMethod("changed", arguments: nil) }
        registrar.addMethodCallDelegate(instance, channel: channel)
        XPlayerCloudPlugin.register(with: registrar)
    }

    deinit { updates?.cancel() }

    /// Evaluates whether a verified Production `originalAppVersion` predates 2.8.0 (build 67).
    /// iOS Production supplies `CFBundleVersion` (integer build); macOS supplies `CFBundleShortVersionString`.
    public static func isPre280ProductionVersion(_ raw: String) -> Bool {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return false }
        if trimmed.contains(".") {
            let parts = trimmed.split(separator: ".", omittingEmptySubsequences: false).map { Int($0) }
            guard !parts.isEmpty, parts.allSatisfy({ $0 != nil }) else { return false }
            let nums = parts.compactMap { $0 }
            let major = nums.count > 0 ? nums[0] : 0
            let minor = nums.count > 1 ? nums[1] : 0
            let patch = nums.count > 2 ? nums[2] : 0
            guard major > 0 || minor > 0 || patch > 0 else { return false }
            return (major, minor, patch) < (2, 8, 0)
        }
        guard let build = Int(trimmed) else { return false }
        return build > 0 && build < 67
    }

    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard #available(iOS 15, macOS 12, *) else {
            if call.method == "state" { result(["supported": false, "active": []]) }
            else { result(FlutterError(code: "unsupported", message: nil, details: nil)) }
            return
        }
        Task { @MainActor in
            do {
                switch call.method {
                case "state":
                    listen()
                    result(await state())
                case "products":
                    let products = try await Product.products(for: tiers.map { prefix + $0 })
                    result(Dictionary(uniqueKeysWithValues: products.map { ($0.id, $0.displayPrice) }))
                case "buy":
                    guard let id = call.arguments as? String, recognizes(id),
                          let product = try await Product.products(for: [id]).first else {
                        result(FlutterError(code: "unavailable", message: nil, details: nil))
                        return
                    }
                    switch try await product.purchase() {
                    case .success(let verification):
                        guard case .verified(let transaction) = verification, transaction.productID == id else {
                            result(FlutterError(code: "unverified", message: nil, details: nil))
                            return
                        }
                        await transaction.finish()
                        result("purchased")
                    case .pending: result("pending")
                    case .userCancelled: result("cancelled")
                    @unknown default: result("pending")
                    }
                case "restore":
                    try await AppStore.sync()
                    result(await state())
                default: result(FlutterMethodNotImplemented)
                }
            } catch StoreKitError.userCancelled {
                if call.method == "buy" { result("cancelled") }
                else { result(FlutterError(code: "cancelled", message: nil, details: nil)) }
            } catch {
                result(FlutterError(code: "store_error", message: error.localizedDescription, details: nil))
            }
        }
    }

    private func recognizes(_ id: String) -> Bool {
        id.hasPrefix(prefix) && tiers.contains(String(id.dropFirst(prefix.count)))
    }

    @available(iOS 15, macOS 12, *)
    @MainActor private func listen() {
        guard updates == nil else { return }
        updates = Task { [weak self] in
            for await change in Transaction.updates {
                guard let self = self, !Task.isCancelled else { return }
                await self.receive(change)
            }
        }
        Task { [weak self] in
            for await change in Transaction.unfinished {
                await self?.receive(change)
            }
        }
    }

    @available(iOS 15, macOS 12, *)
    @MainActor private func receive(_ change: VerificationResult<Transaction>) async {
        guard case .verified(let transaction) = change, recognizes(transaction.productID) else { return }
        await transaction.finish()
        notifyChanges()
    }

    @available(iOS 15, macOS 12, *)
    private func subscriptionEnd(for transaction: Transaction) async -> Date? {
        // If StoreKit is offline, use the expiry of the locally verified transaction.
        guard let status = await transaction.subscriptionStatus else { return transaction.expirationDate }
        guard case .verified(let latest) = status.transaction,
              latest.productID == transaction.productID, latest.revocationDate == nil, !latest.isUpgraded else {
            return nil
        }
        if status.state == .inGracePeriod, case .verified(let renewal) = status.renewalInfo {
            return renewal.gracePeriodExpirationDate
        }
        return status.state == .subscribed ? latest.expirationDate : nil
    }

    @available(iOS 15, macOS 12, *)
    private func checkLegacyLanAccess() async -> Bool {
        if #available(iOS 16.0, macOS 13.0, *) {
            if case .verified(let appTx) = try? await AppTransaction.shared,
               appTx.environment == .production {
                return Self.isPre280ProductionVersion(appTx.originalAppVersion)
            }
        }
        return false
    }

    @available(iOS 15, macOS 12, *)
    private func state() async -> [String: Any] {
        var active: [String] = []
        var expirations: [Date] = []
        // StoreKit includes subscriptions in billing grace and excludes expired/refunded purchases.
        for await entitlement in Transaction.currentEntitlements {
            guard case .verified(let tx) = entitlement, recognizes(tx.productID),
                  tx.revocationDate == nil, !tx.isUpgraded else { continue }
            if tx.productType == .autoRenewable {
                guard let end = await subscriptionEnd(for: tx), end > Date() else { continue }
                expirations.append(end)
            }
            active.append(tx.productID)
        }
        let legacyLan = await checkLegacyLanAccess()
        var data: [String: Any] = [
            "supported": true,
            "active": active,
            "legacyLan": legacyLan,
        ]
        if let end = expirations.min() {
            data["expires"] = Int64(end.timeIntervalSince1970 * 1000)
        }
        return data
    }
}
