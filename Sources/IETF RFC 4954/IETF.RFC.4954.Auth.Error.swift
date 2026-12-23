extension IETF.RFC.`4954`.Auth {

    @frozen public enum Error: Swift::Error, Hashable {

        case line(_ error: IETF.RFC.`4954`.Line.Error)

        case unrecognized

        case missingMechanism

        case unexpectedArgument

        case mechanism(_ error: IETF.RFC.`4954`.Mechanism.Error)
    }
}
