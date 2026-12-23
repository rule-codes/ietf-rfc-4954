import Byte
import IETF_RFC_4648

extension IETF.RFC.`4954` {

    static func encoded(_ bytes: [Byte]) -> String {
        bytes.base64.encoded()
    }

    static func decoded(_ text: some Swift::Collection<Byte>) -> [Byte]? {
        [Byte](base64Encoded: String(decoding: text, as: UTF8.self), strictness: .strict)
    }
}
