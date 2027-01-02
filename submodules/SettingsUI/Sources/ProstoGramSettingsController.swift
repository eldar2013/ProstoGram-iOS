import Foundation
import UIKit
import Display
import SwiftSignalKit
import TelegramCore
import TelegramPresentationData
import TelegramUIPreferences
import ItemListUI
import AccountContext

private func prostoGramSnowSpeedLabel(_ speed: Double) -> String {
    if abs(speed - speed.rounded()) < 0.001 {
        return "\(Int(speed.rounded()))×"
    }
    return String(format: "%.1f×", speed)
}

private final class ProstoGramSettingsControllerArguments {
    let updateShowDeletedMessages: (Bool) -> Void
    let updateLightTheme: (Bool) -> Void
    let updateHideOnline: (Bool) -> Void
    let updateAlwaysOnline: (Bool) -> Void
    let updateHideReadReceipts: (Bool) -> Void
    let updateHideAllActivity: (Bool) -> Void
    let updateSnowEnabled: (Bool) -> Void
    let updateBlizzard: (Bool) -> Void
    let openSnowSpeed: () -> Void

    init(
        updateShowDeletedMessages: @escaping (Bool) -> Void,
        updateLightTheme: @escaping (Bool) -> Void,
        updateHideOnline: @escaping (Bool) -> Void,
        updateAlwaysOnline: @escaping (Bool) -> Void,
        updateHideReadReceipts: @escaping (Bool) -> Void,
        updateHideAllActivity: @escaping (Bool) -> Void,
        updateSnowEnabled: @escaping (Bool) -> Void,
        updateBlizzard: @escaping (Bool) -> Void,
        openSnowSpeed: @escaping () -> Void
    ) {
        self.updateShowDeletedMessages = updateShowDeletedMessages
        self.updateLightTheme = updateLightTheme
        self.updateHideOnline = updateHideOnline
        self.updateAlwaysOnline = updateAlwaysOnline
        self.updateHideReadReceipts = updateHideReadReceipts
        self.updateHideAllActivity = updateHideAllActivity
        self.updateSnowEnabled = updateSnowEnabled
        self.updateBlizzard = updateBlizzard
        self.openSnowSpeed = openSnowSpeed
    }
}

private enum ProstoGramSettingsSection: Int32 {
    case general
    case ghost
    case visual
}

private enum ProstoGramSettingsControllerEntry: ItemListNodeEntry {
    case generalHeader
    case showDeletedMessages(Bool)
    case lightTheme(Bool)
    case ghostHeader
    case hideOnline(Bool)
    case alwaysOnline(Bool)
    case hideReadReceipts(Bool)
    case hideAllActivity(Bool)
    case visualHeader
    case snowEnabled(Bool)
    case snowSpeed(Double)
    case blizzard(Bool)

    var section: ItemListSectionId {
        switch self {
        case .generalHeader, .showDeletedMessages, .lightTheme:
            return ProstoGramSettingsSection.general.rawValue
        case .ghostHeader, .hideOnline, .alwaysOnline, .hideReadReceipts, .hideAllActivity:
            return ProstoGramSettingsSection.ghost.rawValue
        case .visualHeader, .snowEnabled, .snowSpeed, .blizzard:
            return ProstoGramSettingsSection.visual.rawValue
        }
    }

    var stableId: Int32 {
        switch self {
        case .generalHeader:
            return 0
        case .showDeletedMessages:
            return 1
        case .lightTheme:
            return 2
        case .ghostHeader:
            return 3
        case .hideOnline:
            return 4
        case .alwaysOnline:
            return 5
        case .hideReadReceipts:
            return 6
        case .hideAllActivity:
            return 7
        case .visualHeader:
            return 8
        case .snowEnabled:
            return 9
        case .snowSpeed:
            return 10
        case .blizzard:
            return 11
        }
    }

    static func < (lhs: ProstoGramSettingsControllerEntry, rhs: ProstoGramSettingsControllerEntry) -> Bool {
        return lhs.stableId < rhs.stableId
    }

    func item(presentationData: ItemListPresentationData, arguments: Any) -> ListViewItem {
        let arguments = arguments as! ProstoGramSettingsControllerArguments
        let languageCode = presentationData.strings.primaryComponent.languageCode
        switch self {
        case .generalHeader:
            return ItemListSectionHeaderItem(presentationData: presentationData, text: prostoGramText(.generalHeader, languageCode: languageCode), sectionId: self.section)
        case let .showDeletedMessages(value):
            return ItemListSwitchItem(presentationData: presentationData, systemStyle: .glass, title: prostoGramText(.showDeletedMessages, languageCode: languageCode), value: value, sectionId: self.section, style: .blocks, updated: { value in
                arguments.updateShowDeletedMessages(value)
            })
        case let .lightTheme(value):
            return ItemListSwitchItem(presentationData: presentationData, systemStyle: .glass, title: prostoGramText(.lightTheme, languageCode: languageCode), value: value, sectionId: self.section, style: .blocks, updated: { value in
                arguments.updateLightTheme(value)
            })
        case .ghostHeader:
            return ItemListSectionHeaderItem(presentationData: presentationData, text: prostoGramText(.ghostModeHeader, languageCode: languageCode), sectionId: self.section)
        case let .hideOnline(value):
            return ItemListSwitchItem(presentationData: presentationData, systemStyle: .glass, title: prostoGramText(.hideOnline, languageCode: languageCode), value: value, sectionId: self.section, style: .blocks, updated: { value in
                arguments.updateHideOnline(value)
            })
        case let .alwaysOnline(value):
            return ItemListSwitchItem(presentationData: presentationData, systemStyle: .glass, title: prostoGramText(.alwaysOnline, languageCode: languageCode), value: value, sectionId: self.section, style: .blocks, updated: { value in
                arguments.updateAlwaysOnline(value)
            })
        case let .hideReadReceipts(value):
            return ItemListSwitchItem(presentationData: presentationData, systemStyle: .glass, title: prostoGramText(.hideReadReceipts, languageCode: languageCode), value: value, sectionId: self.section, style: .blocks, updated: { value in
                arguments.updateHideReadReceipts(value)
            })
        case let .hideAllActivity(value):
            return ItemListSwitchItem(presentationData: presentationData, systemStyle: .glass, title: prostoGramText(.hideAllActivity, languageCode: languageCode), value: value, sectionId: self.section, style: .blocks, updated: { value in
                arguments.updateHideAllActivity(value)
            })
        case .visualHeader:
            return ItemListSectionHeaderItem(presentationData: presentationData, text: prostoGramText(.visualHeader, languageCode: languageCode), sectionId: self.section)
        case let .snowEnabled(value):
            return ItemListSwitchItem(presentationData: presentationData, systemStyle: .glass, title: prostoGramText(.snow, languageCode: languageCode), value: value, sectionId: self.section, style: .blocks, updated: { value in
                arguments.updateSnowEnabled(value)
            })
        case let .snowSpeed(speed):
            return ItemListDisclosureItem(presentationData: presentationData, systemStyle: .glass, icon: nil, title: prostoGramText(.snowSpeed, languageCode: languageCode), label: prostoGramSnowSpeedLabel(speed), labelStyle: .text, sectionId: self.section, style: .blocks, disclosureStyle: .arrow, action: {
                arguments.openSnowSpeed()
            })
        case let .blizzard(value):
            return ItemListSwitchItem(presentationData: presentationData, systemStyle: .glass, title: prostoGramText(.blizzard, languageCode: languageCode), value: value, sectionId: self.section, style: .blocks, updated: { value in
                arguments.updateBlizzard(value)
            })
        }
    }
}

private func prostoGramSettingsControllerEntries(presentationData: PresentationData, settings: ProstoGramSettings) -> [ProstoGramSettingsControllerEntry] {
    return [
        .generalHeader,
        .showDeletedMessages(settings.showDeletedMessages),
        .lightTheme(settings.lightThemeEnabled),
        .ghostHeader,
        .hideOnline(settings.hideOnline),
        .alwaysOnline(settings.alwaysOnline),
        .hideReadReceipts(settings.hideReadReceipts),
        .hideAllActivity(settings.hideAllActivity),
        .visualHeader,
        .snowEnabled(settings.snowEnabled),
        .snowSpeed(settings.snowSpeed),
        .blizzard(settings.blizzardEnabled)
    ]
}

private func prostoGramSetLightTheme(_ enabled: Bool, context: AccountContext) {
    let accountId = context.account.peerId.toInt64()
    let backupKey = "prostogram.previousPresentationThemeSettings.\(accountId)"
    let accountManager = context.sharedContext.accountManager
    let themeSettingsKey = ApplicationSpecificSharedDataKeys.presentationThemeSettings

    let _ = (accountManager.sharedData(keys: Set([themeSettingsKey]))
    |> take(1)
    |> deliverOnMainQueue).start(next: { sharedData in
        let current = sharedData.entries[themeSettingsKey]?.get(PresentationThemeSettings.self) ?? PresentationThemeSettings.defaultSettings

        if enabled {
            if UserDefaults.standard.data(forKey: backupKey) == nil,
               let data = try? JSONEncoder().encode(current) {
                UserDefaults.standard.set(data, forKey: backupKey)
            }

            let _ = updatePresentationThemeSettingsInteractively(accountManager: accountManager, { settings in
                var settings = settings
                let reference = PresentationThemeReference.builtin(.day)
                settings.theme = reference
                settings.themePreferredBaseTheme[reference.index] = .day
                settings.themeSpecificAccentColors[reference.index] = PresentationThemeAccentColor(
                    index: -1,
                    baseColor: .custom,
                    accentColor: 0x526832,
                    bubbleColors: [0xDCE8B8]
                )
                settings.themeSpecificChatWallpapers[reference.index] = .color(0xF8FAF1)
                settings.automaticThemeSwitchSetting = AutomaticThemeSwitchSetting(
                    force: false,
                    trigger: .explicitNone,
                    theme: .builtin(.night)
                )
                return settings
            }).start()
        } else {
            if let data = UserDefaults.standard.data(forKey: backupKey),
               let previous = try? JSONDecoder().decode(PresentationThemeSettings.self, from: data) {
                let _ = updatePresentationThemeSettingsInteractively(accountManager: accountManager, { _ in previous }).start()
                UserDefaults.standard.removeObject(forKey: backupKey)
            } else {
                let _ = updatePresentationThemeSettingsInteractively(accountManager: accountManager, { settings in
                    var settings = settings
                    settings.theme = .builtin(.dayClassic)
                    settings.automaticThemeSwitchSetting = AutomaticThemeSwitchSetting(
                        force: false,
                        trigger: .system,
                        theme: .builtin(.night)
                    )
                    return settings
                }).start()
            }
        }
    })
}

public func prostoGramSettingsController(context: AccountContext) -> ViewController {
    let store = ProstoGramSettingsStore(accountPeerId: context.account.peerId)
    var openSnowSpeedImpl: (() -> Void)?

    let arguments = ProstoGramSettingsControllerArguments(
        updateShowDeletedMessages: { value in
            store.update { $0.showDeletedMessages = value }
            if !value {
                prostoGramClearDeletedMessages(account: context.account)
            }
        },
        updateLightTheme: { value in
            store.update { $0.lightThemeEnabled = value }
            prostoGramSetLightTheme(value, context: context)
        },
        updateHideOnline: { value in
            store.update { settings in
                settings.hideOnline = value
                if value {
                    settings.alwaysOnline = false
                }
            }
        },
        updateAlwaysOnline: { value in
            store.update { settings in
                settings.alwaysOnline = value
                if value {
                    settings.hideOnline = false
                }
            }
        },
        updateHideReadReceipts: { value in
            store.update { $0.hideReadReceipts = value }
        },
        updateHideAllActivity: { value in
            store.update { $0.hideAllActivity = value }
        },
        updateSnowEnabled: { value in
            store.update { $0.snowEnabled = value }
        },
        updateBlizzard: { value in
            store.update { $0.blizzardEnabled = value }
        },
        openSnowSpeed: {
            openSnowSpeedImpl?()
        }
    )

    let signal = combineLatest(queue: .mainQueue(), context.sharedContext.presentationData, ProstoGramSettingsStore.signal(accountPeerId: context.account.peerId))
    |> deliverOnMainQueue
    |> map { presentationData, settings -> (ItemListControllerState, (ItemListNodeState, Any)) in
        var presentationData = presentationData
        let updatedTheme = presentationData.theme.withModalBlocksBackground()
        presentationData = presentationData.withUpdated(theme: updatedTheme)
        let languageCode = presentationData.strings.primaryComponent.languageCode
        let controllerState = ItemListControllerState(presentationData: ItemListPresentationData(presentationData), title: .text(prostoGramText(.title, languageCode: languageCode)), leftNavigationButton: nil, rightNavigationButton: nil, backNavigationButton: ItemListBackButton(title: presentationData.strings.Common_Back))
        let listState = ItemListNodeState(presentationData: ItemListPresentationData(presentationData), entries: prostoGramSettingsControllerEntries(presentationData: presentationData, settings: settings), style: .blocks, animateChanges: true)
        return (controllerState, (listState, arguments))
    }

    let controller = ItemListController(context: context, state: signal)
    controller.navigationPresentation = .modal
    openSnowSpeedImpl = { [weak controller] in
        guard let controller else {
            return
        }
        controller.push(prostoGramSnowSpeedController(context: context))
    }
    return controller
}

private final class ProstoGramSnowSpeedControllerArguments {
    let select: (Int) -> Void

    init(select: @escaping (Int) -> Void) {
        self.select = select
    }
}

private enum ProstoGramSnowSpeedControllerEntry: ItemListNodeEntry {
    case option(index: Int, title: String, checked: Bool)

    var section: ItemListSectionId {
        return 0
    }

    var stableId: Int32 {
        switch self {
        case let .option(index, _, _):
            return Int32(index)
        }
    }

    static func < (lhs: ProstoGramSnowSpeedControllerEntry, rhs: ProstoGramSnowSpeedControllerEntry) -> Bool {
        return lhs.stableId < rhs.stableId
    }

    func item(presentationData: ItemListPresentationData, arguments: Any) -> ListViewItem {
        let arguments = arguments as! ProstoGramSnowSpeedControllerArguments
        switch self {
        case let .option(index, title, checked):
            return ItemListCheckboxItem(presentationData: presentationData, systemStyle: .glass, title: title, style: .left, checked: checked, zeroSeparatorInsets: false, sectionId: self.section, action: {
                arguments.select(index)
            })
        }
    }
}

public func prostoGramSnowSpeedController(context: AccountContext) -> ViewController {
    let store = ProstoGramSettingsStore(accountPeerId: context.account.peerId)
    let speeds: [Double] = [0.5, 1.0, 1.5, 2.0, 3.0]
    var selectImpl: ((Int) -> Void)?

    let arguments = ProstoGramSnowSpeedControllerArguments(select: { index in
        selectImpl?(index)
    })

    let signal = combineLatest(queue: .mainQueue(), context.sharedContext.presentationData, ProstoGramSettingsStore.signal(accountPeerId: context.account.peerId))
    |> deliverOnMainQueue
    |> map { presentationData, settings -> (ItemListControllerState, (ItemListNodeState, Any)) in
        var presentationData = presentationData
        let updatedTheme = presentationData.theme.withModalBlocksBackground()
        presentationData = presentationData.withUpdated(theme: updatedTheme)
        let languageCode = presentationData.strings.primaryComponent.languageCode
        var entries: [ProstoGramSnowSpeedControllerEntry] = []
        for (index, speed) in speeds.enumerated() {
            entries.append(.option(index: index, title: prostoGramSnowSpeedLabel(speed), checked: abs(settings.snowSpeed - speed) < 0.001))
        }
        let controllerState = ItemListControllerState(presentationData: ItemListPresentationData(presentationData), title: .text(prostoGramText(.snowSpeed, languageCode: languageCode)), leftNavigationButton: nil, rightNavigationButton: nil, backNavigationButton: ItemListBackButton(title: presentationData.strings.Common_Back))
        let listState = ItemListNodeState(presentationData: ItemListPresentationData(presentationData), entries: entries, style: .blocks, animateChanges: false)
        return (controllerState, (listState, arguments))
    }

    let controller = ItemListController(context: context, state: signal)
    controller.navigationPresentation = .modal
    selectImpl = { [weak controller] index in
        guard index >= 0 && index < speeds.count else {
            return
        }
        store.update { $0.snowSpeed = speeds[index] }
        if let navigationController = controller?.navigationController as? NavigationController {
            let _ = navigationController.popViewController(animated: true)
        }
    }
    return controller
}
