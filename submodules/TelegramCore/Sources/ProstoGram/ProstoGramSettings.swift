import Foundation
import Postbox
import SwiftSignalKit

public struct ProstoGramSettings: Equatable, Codable {
    public var showDeletedMessages: Bool
    public var lightThemeEnabled: Bool
    public var hideOnline: Bool
    public var alwaysOnline: Bool
    public var hideReadReceipts: Bool
    public var hideAllActivity: Bool
    public var snowEnabled: Bool
    public var snowSpeed: Double
    public var blizzardEnabled: Bool

    public static let defaults = ProstoGramSettings(
        showDeletedMessages: false,
        hideOnline: false,
        alwaysOnline: false,
        hideReadReceipts: false,
        hideAllActivity: false,
        snowEnabled: false,
        snowSpeed: 1.0,
        blizzardEnabled: false,
        lightThemeEnabled: false
    )

    public init(
        showDeletedMessages: Bool,
        hideOnline: Bool,
        alwaysOnline: Bool,
        hideReadReceipts: Bool,
        hideAllActivity: Bool,
        snowEnabled: Bool,
        snowSpeed: Double,
        blizzardEnabled: Bool,
        lightThemeEnabled: Bool = false
    ) {
        self.showDeletedMessages = showDeletedMessages
        self.lightThemeEnabled = lightThemeEnabled
        self.hideOnline = hideOnline
        self.alwaysOnline = alwaysOnline
        self.hideReadReceipts = hideReadReceipts
        self.hideAllActivity = hideAllActivity
        self.snowEnabled = snowEnabled
        self.snowSpeed = snowSpeed
        self.blizzardEnabled = blizzardEnabled
    }

    private enum CodingKeys: String, CodingKey {
        case showDeletedMessages
        case lightThemeEnabled
        case hideOnline
        case alwaysOnline
        case hideReadReceipts
        case hideAllActivity
        case snowEnabled
        case snowSpeed
        case blizzardEnabled
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.showDeletedMessages = try container.decodeIfPresent(Bool.self, forKey: .showDeletedMessages) ?? false
        self.lightThemeEnabled = try container.decodeIfPresent(Bool.self, forKey: .lightThemeEnabled) ?? false
        self.hideOnline = try container.decodeIfPresent(Bool.self, forKey: .hideOnline) ?? false
        self.alwaysOnline = try container.decodeIfPresent(Bool.self, forKey: .alwaysOnline) ?? false
        self.hideReadReceipts = try container.decodeIfPresent(Bool.self, forKey: .hideReadReceipts) ?? false
        self.hideAllActivity = try container.decodeIfPresent(Bool.self, forKey: .hideAllActivity) ?? false
        self.snowEnabled = try container.decodeIfPresent(Bool.self, forKey: .snowEnabled) ?? false
        self.snowSpeed = try container.decodeIfPresent(Double.self, forKey: .snowSpeed) ?? 1.0
        self.blizzardEnabled = try container.decodeIfPresent(Bool.self, forKey: .blizzardEnabled) ?? false
        self = self.sanitized()
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(self.showDeletedMessages, forKey: .showDeletedMessages)
        try container.encode(self.lightThemeEnabled, forKey: .lightThemeEnabled)
        try container.encode(self.hideOnline, forKey: .hideOnline)
        try container.encode(self.alwaysOnline, forKey: .alwaysOnline)
        try container.encode(self.hideReadReceipts, forKey: .hideReadReceipts)
        try container.encode(self.hideAllActivity, forKey: .hideAllActivity)
        try container.encode(self.snowEnabled, forKey: .snowEnabled)
        try container.encode(self.snowSpeed, forKey: .snowSpeed)
        try container.encode(self.blizzardEnabled, forKey: .blizzardEnabled)
    }

    func sanitized() -> ProstoGramSettings {
        var result = self
        if !result.snowSpeed.isFinite {
            result.snowSpeed = 1.0
        }
        result.snowSpeed = min(max(result.snowSpeed, 0.5), 3.0)
        if result.hideOnline {
            result.alwaysOnline = false
        }
        return result
    }
}

public final class ProstoGramSettingsStore {
    private static let lock = NSLock()
    private static var cache: [Int64: ProstoGramSettings] = [:]
    private static var promises: [Int64: ValuePromise<ProstoGramSettings>] = [:]

    private let accountId: Int64

    public init(accountPeerId: PeerId) {
        self.accountId = accountPeerId.toInt64()
    }

    public init(accountId: Int64) {
        self.accountId = accountId
    }

    private static func defaultsKey(_ accountId: Int64) -> String {
        return "prostogram.settings.\(accountId)"
    }

    private static func loadLocked(_ accountId: Int64) -> ProstoGramSettings {
        if let cached = cache[accountId] {
            return cached
        }
        var value = ProstoGramSettings.defaults
        let key = defaultsKey(accountId)
        if let data = UserDefaults.standard.data(forKey: key), let decoded = try? JSONDecoder().decode(ProstoGramSettings.self, from: data) {
            value = decoded.sanitized()
        }
        cache[accountId] = value
        return value
    }

    public static func current(accountPeerId: PeerId) -> ProstoGramSettings {
        return current(accountId: accountPeerId.toInt64())
    }

    public static func current(accountId: Int64) -> ProstoGramSettings {
        lock.lock()
        let value = loadLocked(accountId)
        lock.unlock()
        return value
    }

    public static func signal(accountPeerId: PeerId) -> Signal<ProstoGramSettings, NoError> {
        return signal(accountId: accountPeerId.toInt64())
    }

    public static func signal(accountId: Int64) -> Signal<ProstoGramSettings, NoError> {
        lock.lock()
        let current = loadLocked(accountId)
        let promise = promiseLocked(accountId, value: current)
        lock.unlock()
        return promise.get()
    }

    public func get() -> ProstoGramSettings {
        let accountId = self.accountId
        ProstoGramSettingsStore.lock.lock()
        let value = ProstoGramSettingsStore.loadLocked(accountId)
        ProstoGramSettingsStore.lock.unlock()
        return value
    }

    private static func promiseLocked(_ accountId: Int64, value: ProstoGramSettings) -> ValuePromise<ProstoGramSettings> {
        if let existing = promises[accountId] {
            return existing
        }
        let created = ValuePromise<ProstoGramSettings>(value, ignoreRepeated: true)
        promises[accountId] = created
        return created
    }

    public func update(_ f: (inout ProstoGramSettings) -> Void) {
        let accountId = self.accountId
        ProstoGramSettingsStore.lock.lock()
        var value = ProstoGramSettingsStore.loadLocked(accountId)
        f(&value)
        value = value.sanitized()
        ProstoGramSettingsStore.cache[accountId] = value
        if let data = try? JSONEncoder().encode(value) {
            UserDefaults.standard.set(data, forKey: ProstoGramSettingsStore.defaultsKey(accountId))
        }
        let promise = ProstoGramSettingsStore.promiseLocked(accountId, value: value)
        ProstoGramSettingsStore.lock.unlock()
        promise.set(value)
    }
}

public enum ProstoGramText {
    case title
    case generalHeader
    case showDeletedMessages
    case lightTheme
    case ghostModeHeader
    case hideOnline
    case alwaysOnline
    case hideReadReceipts
    case hideAllActivity
    case visualHeader
    case snow
    case snowSpeed
    case blizzard
    case deletedLabel

    public func string(languageCode: String) -> String {
        let isRussian = languageCode.lowercased().hasPrefix("ru")
        switch self {
        case .title:
            return "ProstoGram"
        case .generalHeader:
            return isRussian ? "Основные" : "General"
        case .showDeletedMessages:
            return isRussian ? "Показывать удалённые сообщения" : "Show Deleted Messages"
        case .lightTheme:
            return isRussian ? "Светлая оливковая тема" : "Light Olive Theme"
        case .ghostModeHeader:
            return isRussian ? "Режим призрака" : "Ghost Mode"
        case .hideOnline:
            return isRussian ? "Скрыть онлайн" : "Hide Online"
        case .alwaysOnline:
            return isRussian ? "Всегда показывать онлайн" : "Always Show Online"
        case .hideReadReceipts:
            return isRussian ? "Скрыть прочитанные сообщения" : "Hide Read Receipts"
        case .hideAllActivity:
            return isRussian ? "Скрыть все индикаторы активности" : "Hide All Activity Indicators"
        case .visualHeader:
            return isRussian ? "Визуал" : "Visual"
        case .snow:
            return isRussian ? "Снег" : "Snow"
        case .snowSpeed:
            return isRussian ? "Скорость падения" : "Fall Speed"
        case .blizzard:
            return isRussian ? "Метель" : "Blizzard"
        case .deletedLabel:
            return isRussian ? "Удалено" : "Deleted"
        }
    }
}

public func prostoGramText(_ text: ProstoGramText, languageCode: String) -> String {
    return text.string(languageCode: languageCode)
}
