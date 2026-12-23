import ASCII
import Byte
public import IETF_RFC_5321

extension IETF.RFC.`4954` {

    @frozen public enum Submitter: Hashable {

        case unknown

        case mailbox(IETF.RFC.`5321`.Mailbox)
    }
}

extension IETF.RFC.`4954`.Submitter {

    private static let keyword = "AUTH"

    private static let brackets = "<>"

    public init(_ parameter: IETF.RFC.`5321`.Parameter) throws(Error) {
        guard parameter.keyword.description == Self.keyword else { throw .keyword(parameter.keyword) }
        guard let value = parameter.value, let decoded = Self.decoded(xtext: value) else { throw .encoding }
        guard !decoded.elementsEqual(Self.brackets.utf8.lazy.map(Byte.init(bitPattern:))) else {
            self = .unknown
            return
        }
        do throws(IETF.RFC.`5321`.Mailbox.Error) {
            self = .mailbox(try IETF.RFC.`5321`.Mailbox(ascii: decoded))
        } catch {
            throw .mailbox(error)
        }
    }

    public func parameter() throws(IETF.RFC.`5321`.Parameter.Error) -> IETF.RFC.`5321`.Parameter {
        let keyword: IETF.RFC.`5321`.Keyword
        do throws(IETF.RFC.`5321`.Keyword.Error) {
            keyword = try .init(Self.keyword)
        } catch {
            throw .invalidKeyword(error)
        }
        let value =
            switch self {
            case .unknown: Self.brackets
            case .mailbox(let mailbox): Self.xtext(mailbox.description)
            }
        return try .init(keyword, value: value)
    }

    private static func isPlain(_ byte: UInt8) -> Bool {
        ASCII.Classification.isVisible(byte) && byte != ASCII.Code.plusSign.underlying
            && byte != ASCII.Code.equalsSign.underlying
    }

    private static func xtext(_ text: String) -> String {
        let digits = Array("0123456789ABCDEF".utf8)
        var result: [UInt8] = []
        result.reserveCapacity(text.utf8.count)
        for byte in text.utf8 {
            guard !isPlain(byte) else {
                result.append(byte)
                continue
            }
            result += [ASCII.Code.plusSign.underlying, digits[Int(byte >> 4)], digits[Int(byte & 0x0F)]]
        }
        return String(decoding: result, as: UTF8.self)
    }

    private static func decoded(xtext: String) -> [Byte]? {
        var result: [Byte] = []
        result.reserveCapacity(xtext.utf8.count)
        var rest = xtext.utf8.makeIterator()
        while let byte = rest.next() {
            guard byte == ASCII.Code.plusSign.underlying else {
                guard isPlain(byte) else { return nil }
                result.append(Byte(bitPattern: byte))
                continue
            }
            guard let high = rest.next().flatMap(nibble), let low = rest.next().flatMap(nibble) else { return nil }
            result.append(Byte(bitPattern: high << 4 | low))
        }
        return result
    }

    private static func nibble(_ byte: UInt8) -> UInt8? {
        Character(Unicode.Scalar(byte)).hexDigitValue.map(UInt8.init(truncatingIfNeeded:))
    }
}
