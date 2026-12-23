public import Byte
public import IETF_RFC_5321

extension IETF.RFC.`4954` {

    @frozen public enum Status: Hashable, CaseIterable {

        case succeeded

        case transitionNeeded

        case temporaryFailure

        case lineTooLong

        case authenticationRequired

        case tooWeak

        case invalidCredentials

        case encryptionRequired
    }
}

extension IETF.RFC.`4954`.Status {

    public var code: UInt16 {
        switch self {
        case .succeeded: 235
        case .transitionNeeded: 432
        case .temporaryFailure: 454
        case .lineTooLong: 500
        case .authenticationRequired: 530
        case .tooWeak: 534
        case .invalidCredentials: 535
        case .encryptionRequired: 538
        }
    }

    public var enhanced: String {
        switch self {
        case .succeeded: "2.7.0"
        case .transitionNeeded: "4.7.12"
        case .temporaryFailure: "4.7.0"
        case .lineTooLong: "5.5.6"
        case .authenticationRequired: "5.7.0"
        case .tooWeak: "5.7.9"
        case .invalidCredentials: "5.7.8"
        case .encryptionRequired: "5.7.11"
        }
    }

    public var explanation: String {
        switch self {
        case .succeeded: "Authentication succeeded"
        case .transitionNeeded: "A password transition is needed"
        case .temporaryFailure: "Temporary authentication failure"
        case .lineTooLong: "Authentication exchange line is too long"
        case .authenticationRequired: "Authentication required"
        case .tooWeak: "Authentication mechanism is too weak"
        case .invalidCredentials: "Authentication credentials invalid"
        case .encryptionRequired: "Encryption required for requested authentication mechanism"
        }
    }

    public init?(_ reply: IETF.RFC.`5321`.Reply) {
        guard let status = Self.allCases.first(where: { IETF.RFC.`5321`.Reply.Code(rawValue: $0.code) == reply.code }) else { return nil }
        if status == .lineTooLong {
            guard reply.lines.first?.description.hasPrefix(status.enhanced) == true else { return nil }
        }
        self = status
    }
}

extension [Byte] {

    public init(_ status: IETF.RFC.`4954`.Status) {
        self = "\(status.code) \(status.enhanced) \(status.explanation)\r\n".utf8.map(Byte.init(bitPattern:))
    }
}
