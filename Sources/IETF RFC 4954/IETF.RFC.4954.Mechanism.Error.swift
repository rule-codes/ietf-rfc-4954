public import Byte

extension IETF.RFC.`4954`.Mechanism {

    @frozen public enum Error: Swift::Error, Hashable {

        case empty

        case tooLong(_ length: Int)

        case invalidByte(_ byte: Byte)
    }
}
