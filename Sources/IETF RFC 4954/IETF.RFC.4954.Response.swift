public import Byte

extension IETF.RFC.`4954` {

    @frozen public struct Response: Hashable {

        public let bytes: [Byte]

        public init(_ bytes: [Byte]) {
            self.bytes = bytes
        }
    }
}

extension IETF.RFC.`4954`.Response: CustomStringConvertible, CustomDebugStringConvertible, CustomReflectable {

    public var description: String {
        "<redacted>"
    }

    public var debugDescription: String {
        description
    }

    public var customMirror: Mirror {
        Mirror(self, children: [:])
    }
}
