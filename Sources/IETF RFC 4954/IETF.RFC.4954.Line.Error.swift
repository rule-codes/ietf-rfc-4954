extension IETF.RFC.`4954`.Line {

    @frozen public enum Error: Swift::Error, Hashable {

        case tooLong(_ length: Int)

        case unterminated

        case encoding
    }
}
