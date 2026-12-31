//
//  HackleSubscriptionChannel.swift
//  Hackle
//
//  Created by sungwoo.yeo on 12/30/26.
//

@objc public enum HackleSubscriptionChannel: Int, RawRepresentable, Sendable {
    case push
    case sms
    case kakao
    case email

    public typealias RawValue = String

    public init?(rawValue: RawValue) {
        switch rawValue {
        case "PUSH":
            self = .push
        case "SMS":
            self = .sms
        case "KAKAO":
            self = .kakao
        case "EMAIL":
            self = .email
        default:
            return nil
        }
    }

    public var rawValue: RawValue {
        switch self {
        case .push:
            return "PUSH"
        case .sms:
            return "SMS"
        case .kakao:
            return "KAKAO"
        case .email:
            return "EMAIL"
        }
    }

    var eventKey: String {
        switch self {
        case .push:
            return "$push_subscriptions"
        case .sms:
            return "$sms_subscriptions"
        case .kakao:
            return "$kakao_subscriptions"
        case .email:
            return "$email_subscriptions"
        }
    }
}
