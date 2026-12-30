//
//  HackleInvokeParameters.swift
//  Hackle
//
//  Created by sungwoo.yeo on 8/12/25.
//

import Foundation

typealias HackleBrowserProperties = [String: Any]
typealias HackleInvokeParameters = [String: Any?]

extension HackleInvokeParameters {
    /// 사용자 정보를 [String: Any] 형태로 반환합니다.
    /// - Returns: 사용자 정보 딕셔너리 또는 `nil`
    func userAsDictionary() -> [String: Any]? {
        self["user"] as? [String: Any]
    }

    /// 사용자 ID를 반환합니다.
    /// - Returns: 문자열은 `.some(userId)`, 명시적 null은 `.some(nil)`, 누락 또는 잘못된 타입은 `nil`
    func userId() -> String?? {
        guard let value = self["userId"] else {
            return nil
        }
        if value == nil || value is NSNull {
            return .some(nil)
        }
        guard let userId = value as? String else {
            return nil
        }
        return .some(userId)
    }

    /// 기기 ID를 반환합니다.
    /// - Returns: 기기 ID 또는 `nil`
    func deviceId() -> String? {
        self["deviceId"] as? String
    }

    /// 프로퍼티의 키를 반환합니다.
    /// - Returns: 프로퍼티 키 또는 `nil`
    func key() -> String? {
        self["key"] as? String
    }

    /// 프로퍼티의 값을 반환합니다.
    /// - Returns: 프로퍼티 값 (`Any?`)
    func value() -> Any? {
        self["value"] ?? nil
    }

    /// UserProperty 업데이트를 위한 operations 객체를 `PropertyOperationsDto` 형태로 반환합니다.
    /// - Returns: PropertyOperationsDto 객체 또는 `nil`
    func propertyOperationDto() -> PropertyOperationsDto? {
        self["operations"] as? PropertyOperationsDto
    }

    /// HackleSubscriptionOperations 업데이트를 위한 operations 객체를 `HackleSubscriptionOperationsDto` 형태로 반환합니다.
    /// - Returns: HackleSubscriptionOperationsDto 객체 또는 `nil`
    func subscriptionOperationDto() -> HackleSubscriptionOperationsDto? {
        self["operations"] as? HackleSubscriptionOperationsDto
    }

    /// 수신동의 채널을 반환합니다.
    /// - Returns: `HackleSubscriptionChannel` 또는 `nil`
    func subscriptionChannel() -> HackleSubscriptionChannel? {
        guard let channel = self["channel"] as? String else {
            return nil
        }
        return HackleSubscriptionChannel(rawValue: channel)
    }

    /// 사용자의 전화번호를 반환합니다.
    /// - Returns: 전화번호 또는 `nil`
    func phoneNumber() -> String? {
        self["phoneNumber"] as? String
    }

    /// 사용자의 이메일을 반환합니다.
    /// - Returns: 이메일 또는 `nil`
    func email() -> String? {
        self["email"] as? String
    }

    /// 실험 키(Experiment Key)를 `Int64` 타입으로 반환합니다.
    /// - Returns: 실험 키 또는 `nil`
    func experimentKey() -> Int? {
        self["experimentKey"] as? Int
    }

    /// 기능 플래그 키(Feature Key)를 `Int` 타입으로 반환합니다.
    /// - Returns: 기능 플래그 키 또는 `nil`
    func featureKey() -> Int? {
        self["featureKey"] as? Int
    }

    /// 트래킹할 이벤트를 반환합니다.
    /// - Returns: `Event` 객체, 또는 `nil`
    func event() -> Event? {
        if let eventKey = self["event"] as? String {
            return HackleEventBuilder(key: eventKey).build()
        }

        if let eventDto = self["event"] as? EventDto,
           let event = Event.from(dto: eventDto)
        {
            return event
        }

        return nil
    }

    /// 원격 구성(Remote Config)에서 가져올 값의 타입("string", "number", "boolean")을 반환합니다.
    /// - Returns: 값의 타입 또는 `nil`
    func valueType() -> String? {
        self["valueType"] as? String
    }

    /// 원격 구성(Remote Config) 조회 시 사용할 string 기본값을 반환합니다.
    /// - Returns: 기본값 (`Any?`)
    func defaultStringValue() -> String? {
        self["defaultValue"] as? String
    }

    /// 원격 구성(Remote Config) 조회 시 사용할 double 기본값을 반환합니다.
    /// - Returns: 기본값 (`Any?`)
    func defaultDoubleValue() -> Double? {
        self["defaultValue"] as? Double
    }

    /// 원격 구성(Remote Config) 조회 시 사용할 bool 기본값을 반환합니다.
    /// - Returns: 기본값 (`Any?`)
    func defaultBoolValue() -> Bool? {
        self["defaultValue"] as? Bool
    }

    /// 현재 화면의 이름을 반환합니다.
    /// - Returns: 화면 이름 또는 `nil`
    func screenName() -> String? {
        self["screenName"] as? String
    }

    /// 현재 화면의 클래스 이름을 반환합니다.
    /// - Returns: 클래스 이름 또는 `null`
    func className() -> String? {
        self["className"] as? String
    }

    /// opt-out 추적 여부를 반환합니다.
    /// - Returns: opt-out 여부 또는 `nil`
    func optOut() -> Bool? {
        self["optOut"] as? Bool
    }

    /// InAppMessageView의 id를 반환합니다
    /// - Returns: `InAppMessageView.id` or `nil`
    func viewId() -> String? {
        self["viewId"] as? String
    }
}
