//
//  DefaultRemoteConfig.swift
//  Hackle
//
//  Created by yong on 2022/11/24.
//

import Foundation

class DefaultRemoteConfig: HackleRemoteConfig {
    private let hackleAppCore: HackleAppCore

    init(hackleAppCore: HackleAppCore) {
        self.hackleAppCore = hackleAppCore
    }

    func getString(forKey: String, defaultValue: String) -> String {
        FunctionCallMetrics.record("HackleRemoteConfig", "getString(forKey,defaultValue)")
        return hackleAppCore
            .remoteConfig(key: forKey, defaultValue: HackleValue(value: defaultValue), hackleAppContext: .default)
            .value.stringOrNil ?? defaultValue
    }

    func getInt(forKey: String, defaultValue: Int) -> Int {
        FunctionCallMetrics.record("HackleRemoteConfig", "getInt(forKey,defaultValue)")
        return hackleAppCore
            .remoteConfig(key: forKey, defaultValue: HackleValue(value: defaultValue), hackleAppContext: .default)
            .value.doubleOrNil?.toIntOrNil() ?? defaultValue
    }

    func getDouble(forKey: String, defaultValue: Double) -> Double {
        FunctionCallMetrics.record("HackleRemoteConfig", "getDouble(forKey,defaultValue)")
        return hackleAppCore
            .remoteConfig(key: forKey, defaultValue: HackleValue(value: defaultValue), hackleAppContext: .default)
            .value.doubleOrNil ?? defaultValue
    }

    func getBool(forKey: String, defaultValue: Bool) -> Bool {
        FunctionCallMetrics.record("HackleRemoteConfig", "getBool(forKey,defaultValue)")
        return hackleAppCore
            .remoteConfig(key: forKey, defaultValue: HackleValue(value: defaultValue), hackleAppContext: .default)
            .value.boolOrNil ?? defaultValue
    }
}
