import Byte
import IETF_RFC_4954
import Testing

@Suite
struct `IETF.RFC.4954.Auth Tests` {

    static let secret = Wire.bytes("test\0test\u{0}1234")

    @Test
    func `PLAIN with an initial response is the first example of section 4_1`() throws {
        let line = "AUTH PLAIN dGVzdAB0ZXN0ADEyMzQ=\r\n"
        let auth = IETF.RFC.`4954`.Auth(.plain, initial: .init(Wire.bytes("test\0test\u{0}1234")))

        #expect(try Wire.text([Byte](auth)) == line)
        #expect(try IETF.RFC.`4954`.Auth(ascii: Wire.bytes(line)) == auth)
    }

    @Test
    func `AUTH without an initial response has two words`() throws {
        let auth = IETF.RFC.`4954`.Auth(.plain)

        #expect(try Wire.text([Byte](auth)) == "AUTH PLAIN\r\n")
        #expect(try IETF.RFC.`4954`.Auth(ascii: Wire.bytes("AUTH PLAIN\r\n")) == auth)
    }

    @Test
    func `an empty initial response is a single equals sign`() throws {
        let auth = try IETF.RFC.`4954`.Auth(.init("EXTERNAL"), initial: .init([]))

        #expect(try Wire.text([Byte](auth)) == "AUTH EXTERNAL =\r\n")
        #expect(try IETF.RFC.`4954`.Auth(ascii: Wire.bytes("AUTH EXTERNAL =\r\n")) == auth)
    }

    @Test
    func `the verb and the mechanism are read in any case`() throws {
        let auth = try IETF.RFC.`4954`.Auth(ascii: Wire.bytes("auth cram-md5 \r\n"))

        #expect(auth.mechanism.name == "CRAM-MD5")
        #expect(auth.initial == nil)
    }

    @Test(arguments: [" ", "\t", " \t "])
    func `white space at the end of the line is no argument`(end: String) throws {
        #expect(try IETF.RFC.`4954`.Auth(ascii: Wire.bytes("AUTH PLAIN\(end)\r\n")) == .init(.plain))
    }

    @Test
    func `two spaces in a row are refused`() {
        #expect(throws: IETF.RFC.`4954`.Auth.Error.mechanism(.empty)) {
            try IETF.RFC.`4954`.Auth(ascii: Wire.bytes("AUTH  PLAIN\r\n"))
        }
        #expect(throws: IETF.RFC.`4954`.Auth.Error.unexpectedArgument) {
            try IETF.RFC.`4954`.Auth(ascii: Wire.bytes("AUTH PLAIN  AAAA\r\n"))
        }
    }

    @Test(arguments: ["=AAA", "AAA=BBB", "AAA", "AA!A", "==", "AAAA=", "****"])
    func `an initial response that is not base64 is refused`(word: String) {
        #expect(throws: IETF.RFC.`4954`.Auth.Error.line(.encoding)) {
            try IETF.RFC.`4954`.Auth(ascii: Wire.bytes("AUTH PLAIN \(word)\r\n"))
        }
    }

    @Test
    func `a line that is no AUTH command is refused`() {
        #expect(throws: IETF.RFC.`4954`.Auth.Error.unrecognized) {
            try IETF.RFC.`4954`.Auth(ascii: Wire.bytes("NOOP\r\n"))
        }
        #expect(throws: IETF.RFC.`4954`.Auth.Error.missingMechanism) {
            try IETF.RFC.`4954`.Auth(ascii: Wire.bytes("AUTH\r\n"))
        }
        #expect(throws: IETF.RFC.`4954`.Auth.Error.unexpectedArgument) {
            try IETF.RFC.`4954`.Auth(ascii: Wire.bytes("AUTH PLAIN AAAA AAAA\r\n"))
        }
        #expect(throws: IETF.RFC.`4954`.Auth.Error.mechanism(.invalidByte(Byte(bitPattern: 46)))) {
            try IETF.RFC.`4954`.Auth(ascii: Wire.bytes("AUTH A.B\r\n"))
        }
        #expect(throws: IETF.RFC.`4954`.Auth.Error.line(.unterminated)) {
            try IETF.RFC.`4954`.Auth(ascii: Wire.bytes("AUTH PLAIN\n"))
        }
    }

    @Test
    func `a mechanism name has one to twenty characters`() throws {
        #expect(try IETF.RFC.`4954`.Mechanism(String(repeating: "A", count: 20)).name.count == 20)
        #expect(throws: IETF.RFC.`4954`.Mechanism.Error.tooLong(21)) {
            try IETF.RFC.`4954`.Mechanism(String(repeating: "A", count: 21))
        }
        #expect(throws: IETF.RFC.`4954`.Mechanism.Error.empty) { try IETF.RFC.`4954`.Mechanism("") }
    }

    @Test
    func `an AUTH command keeps the command line limit`() throws {
        let fits = IETF.RFC.`4954`.Auth(.plain, initial: .init(Wire.bytes(String(repeating: "a", count: 372))))
        let over = IETF.RFC.`4954`.Auth(.plain, initial: .init(Wire.bytes(String(repeating: "a", count: 375))))

        #expect(try [Byte](fits).count == 509)
        #expect(throws: IETF.RFC.`4954`.Line.Error.tooLong(513)) { try [Byte](over) }
    }

    @Test
    func `a printed command shows no password`() throws {
        let auth = IETF.RFC.`4954`.Auth(.plain, initial: .init(Wire.bytes("\0tim\0tanstaaf")))
        let answer = IETF.RFC.`4954`.Answer.response(.init(Wire.bytes("tanstaaf")))
        var dumped = ""
        dump(auth, to: &dumped)
        dump(answer, to: &dumped)

        for text in [dumped, "\(auth)", String(reflecting: auth), "\(answer)", String(reflecting: answer)] {
            #expect(!text.contains("tanstaaf"))
            #expect(!text.contains("116"))
        }
    }
}
