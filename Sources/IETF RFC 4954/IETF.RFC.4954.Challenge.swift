public import Byte
public import IETF_RFC_5321

extension IETF.RFC.`4954` {

    @frozen public struct Challenge: Hashable {

        public let bytes: [Byte]

        public init(_ bytes: [Byte] = []) {
            self.bytes = bytes
        }
    }
}

extension IETF.RFC.`4954`.Challenge {

    static let code: UInt16 = 334

    public init(_ reply: IETF.RFC.`5321`.Reply) throws(Error) {
        guard IETF.RFC.`5321`.Reply.Code(rawValue: Self.code) == reply.code else { throw .code(reply.code) }
        guard reply.lines.count == 1, let line = reply.lines.first else { throw .lines(reply.lines.count) }
        guard let bytes = IETF.RFC.`4954`.decoded(line.description.utf8.lazy.map(Byte.init(bitPattern:))) else {
            throw .encoding
        }
        self.init(bytes)
    }
}

extension [Byte] {

    public init(
        _ challenge: IETF.RFC.`4954`.Challenge,
        limit: IETF.RFC.`5321`.Limit = .authentication
    ) throws(IETF.RFC.`4954`.Line.Error) {
        self = try IETF.RFC.`4954`.line(
            "\(IETF.RFC.`4954`.Challenge.code) \(IETF.RFC.`4954`.encoded(challenge.bytes))",
            limit: limit
        )
    }
}
