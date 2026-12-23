import Byte
import IETF_RFC_4954
import Testing

@Suite
struct `IETF.RFC.4954.Status Tests` {

    @Test(arguments: IETF.RFC.`4954`.Status.allCases)
    func `each code of section 6 is written and read`(status: IETF.RFC.`4954`.Status) throws {
        let reply = try Wire.reply(Wire.text([Byte](status)))

        #expect(reply.code.rawValue == status.code)
        #expect(IETF.RFC.`4954`.Status(reply) == status)
    }

    @Test
    func `the success reply is that of the examples`() throws {
        #expect(Wire.text([Byte](IETF.RFC.`4954`.Status.succeeded)) == "235 2.7.0 Authentication succeeded\r\n")
        #expect(try IETF.RFC.`4954`.Status(Wire.reply("235 2.7.0 Authentication successful\r\n")) == .succeeded)
    }

    @Test
    func `a 500 without the status 5_5_6 is no authentication code`() throws {
        #expect(try IETF.RFC.`4954`.Status(Wire.reply("500 5.5.2 Syntax error\r\n")) == nil)
        #expect(try IETF.RFC.`4954`.Status(Wire.reply("250 OK\r\n")) == nil)
    }

    @Test
    func `the mechanisms are read from the answer to EHLO`() throws {
        let reply = try Wire.reply("250-smtp.example.com Hello client.example.com\r\n250 AUTH GSSAPI DIGEST-MD5 PLAIN\r\n")
        let offer = try #require(IETF.RFC.`5321`.Extension.Offer(reply))
        let mechanisms = try #require(IETF.RFC.`4954`.Mechanism.offered(by: offer))

        #expect(mechanisms.map(\.name) == ["GSSAPI", "DIGEST-MD5", "PLAIN"])
        #expect(try IETF.RFC.`4954`.Mechanism.line(offering: mechanisms).description == "AUTH GSSAPI DIGEST-MD5 PLAIN")
    }

    @Test
    func `a server without AUTH offers no mechanism`() throws {
        let offer = try #require(IETF.RFC.`5321`.Extension.Offer(Wire.reply("250-a.example Hello\r\n250 STARTTLS\r\n")))

        #expect(IETF.RFC.`4954`.Mechanism.offered(by: offer) == nil)
    }
}
