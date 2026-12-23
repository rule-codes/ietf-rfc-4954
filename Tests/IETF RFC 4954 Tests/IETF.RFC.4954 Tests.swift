import Byte
import IETF_RFC_4954
import Testing

enum Wire {

    static func bytes(_ text: String) -> [Byte] {
        text.utf8.map(Byte.init(bitPattern:))
    }

    static func text(_ bytes: [Byte]) -> String {
        String(decoding: bytes.map(\.bitPattern), as: UTF8.self)
    }

    static func reply(_ lines: String) throws -> IETF.RFC.`5321`.Reply {
        var stream = IETF.RFC.`5321`.Reply.Stream(limit: .authentication)
        stream.append(bytes(lines))
        return try #require(try stream.next())
    }
}
