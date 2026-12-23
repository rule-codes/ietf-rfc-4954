import Byte
import IETF_RFC_4954
import Testing

@Suite
struct `IETF.RFC.4954.Answer Tests` {

    @Test
    func `an empty challenge keeps the space after its code`() throws {
        #expect(try Wire.text([Byte](IETF.RFC.`4954`.Challenge())) == "334 \r\n")
        #expect(try IETF.RFC.`4954`.Challenge(Wire.reply("334 \r\n")) == .init())
    }

    @Test
    func `PLAIN after an empty challenge is the second example of section 4_1`() throws {
        let line = "dGVzdAB0ZXN0ADEyMzQ=\r\n"
        let response = IETF.RFC.`4954`.Answer.response(.init(Wire.bytes("test\0test\u{0}1234")))

        #expect(try IETF.RFC.`4954`.Answer(ascii: Wire.bytes(line)) == response)
        #expect(try Wire.text([Byte](response)) == line)
    }

    @Test
    func `the CRAM-MD5 example of section 4_1 is read and written`() throws {
        let challenge = "334 PDQxOTI5NDIzNDEuMTI4Mjg0NzJAc291cmNlZm91ci5hbmRyZXcuY211LmVkdT4=\r\n"
        let answer = "cmpzMyBlYzNhNTlmZWQzOTVhYmExZWM2MzY3YzRmNGI0MWFjMA==\r\n"

        let read = try IETF.RFC.`4954`.Challenge(Wire.reply(challenge))
        #expect(Wire.text(read.bytes) == "<4192942341.12828472@sourcefour.andrew.cmu.edu>")
        #expect(try Wire.text([Byte](read)) == challenge)

        let response = IETF.RFC.`4954`.Answer.response(.init(Wire.bytes("rjs3 ec3a59fed395aba1ec6367c4f4b41ac0")))
        #expect(try Wire.text([Byte](response)) == answer)
        #expect(try IETF.RFC.`4954`.Answer(ascii: Wire.bytes(answer)) == response)
    }

    @Test
    func `a star cancels the exchange`() throws {
        #expect(try Wire.text([Byte](IETF.RFC.`4954`.Answer.cancel)) == "*\r\n")
        #expect(try IETF.RFC.`4954`.Answer(ascii: Wire.bytes("*\r\n")) == .cancel)
    }

    @Test
    func `an empty line is an empty response`() throws {
        #expect(try IETF.RFC.`4954`.Answer(ascii: Wire.bytes("\r\n")) == .response(.init([])))
        #expect(try Wire.text([Byte](IETF.RFC.`4954`.Answer.response(.init([])))) == "\r\n")
    }

    @Test(arguments: ["=AAA", "AAA=BBB", "AAA", "AA AA", "**", "="])
    func `an answer that is not base64 is refused`(line: String) {
        #expect(throws: IETF.RFC.`4954`.Line.Error.encoding) {
            try IETF.RFC.`4954`.Answer(ascii: Wire.bytes("\(line)\r\n"))
        }
    }

    @Test
    func `a challenge is one 334 line of base64`() throws {
        #expect(throws: IETF.RFC.`4954`.Challenge.Error.code(.completed)) {
            try IETF.RFC.`4954`.Challenge(Wire.reply("250 AAAA\r\n"))
        }
        #expect(throws: IETF.RFC.`4954`.Challenge.Error.lines(2)) {
            try IETF.RFC.`4954`.Challenge(Wire.reply("334-AAAA\r\n334 AAAA\r\n"))
        }
        #expect(throws: IETF.RFC.`4954`.Challenge.Error.encoding) {
            try IETF.RFC.`4954`.Challenge(Wire.reply("334 Username:\r\n"))
        }
    }

    @Test
    func `lines of an exchange run to 12288 octets`() throws {
        let longest = Wire.bytes(String(repeating: "A", count: 12_284) + "\r\n")
        let over = Wire.bytes(String(repeating: "A", count: 12_288) + "\r\n")

        #expect(longest.count == 12_286)
        _ = try IETF.RFC.`4954`.Answer(ascii: longest)
        #expect(throws: IETF.RFC.`4954`.Line.Error.tooLong(12_290)) { try IETF.RFC.`4954`.Answer(ascii: over) }

        let challenge = IETF.RFC.`4954`.Challenge(Wire.bytes(String(repeating: "a", count: 9_210)))
        let line = try [Byte](challenge)
        #expect(line.count == 12_286)
        #expect(try IETF.RFC.`4954`.Challenge(Wire.reply(Wire.text(line))) == challenge)
    }
}
