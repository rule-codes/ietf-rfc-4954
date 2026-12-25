import ASCII
import Byte
import Cardinal
import IETF_RFC_5321

extension IETF.RFC.`4954` {

    static func content(
        of bytes: some Swift::Collection<Byte>,
        limit: IETF.RFC.`5321`.Limit
    ) throws(Line.Error) -> ArraySlice<Byte> {
        let line = [Byte](bytes)
        guard limit.allows(Cardinal(UInt(line.count))) else { throw .tooLong(line.count) }
        guard line.suffix(2) == [ASCII.Code.cr.byte, ASCII.Code.lf.byte] else { throw .unterminated }
        return line.dropLast(2)
    }

    static func line(_ text: String, limit: IETF.RFC.`5321`.Limit) throws(Line.Error) -> [Byte] {
        let line = "\(text)\r\n".utf8
        guard limit.allows(Cardinal(UInt(line.count))) else { throw .tooLong(line.count) }
        return line.map(Byte.init(bitPattern:))
    }

    @frozen public enum Line {}
}
