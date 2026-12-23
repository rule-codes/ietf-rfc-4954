import Byte
import IETF_RFC_4954
import Testing

@Suite
struct `IETF.RFC.4954.Submitter Tests` {

    @Test
    func `the first example of section 5_1 encodes the mailbox as xtext`() throws {
        let line = "MAIL FROM:<e=mc2@example.com> AUTH=e+3Dmc2@example.com\r\n"
        let mailbox = try IETF.RFC.`5321`.Mailbox("e=mc2@example.com")
        let submitter = IETF.RFC.`4954`.Submitter.mailbox(mailbox)
        let command = try IETF.RFC.`5321`.Command(ascii: Wire.bytes(line), limit: .authenticatedMail)

        guard case .mail(let path, let parameters) = command else {
            Issue.record("not a MAIL command")
            return
        }
        let parameter = try #require(parameters.first)
        #expect(try IETF.RFC.`4954`.Submitter(parameter) == submitter)
        #expect(try submitter.parameter() == parameter)

        let written = try [Byte](IETF.RFC.`5321`.Command.mail(from: path, [submitter.parameter()]))
        #expect(Wire.text(written) == line)
    }

    @Test
    func `the second example of section 5_1 names no submitter`() throws {
        let line = "MAIL FROM:<john+@example.org> AUTH=<>\r\n"
        let command = try IETF.RFC.`5321`.Command(ascii: Wire.bytes(line))

        guard case .mail(_, let parameters) = command else {
            Issue.record("not a MAIL command")
            return
        }
        #expect(try IETF.RFC.`4954`.Submitter(#require(parameters.first)) == .unknown)
        #expect(try IETF.RFC.`4954`.Submitter.unknown.parameter().description == "AUTH=<>")
    }

    @Test(arguments: ["e+3", "e+ZZ@example.com", "a+40"])
    func `a value that is no xtext is refused`(value: String) throws {
        let parameter = try IETF.RFC.`5321`.Parameter(ascii: Wire.bytes("AUTH=\(value)"))

        #expect(throws: (any Swift.Error).self) { try IETF.RFC.`4954`.Submitter(parameter) }
    }

    @Test
    func `MAIL with AUTH runs 500 characters past a command line`() {
        #expect(IETF.RFC.`5321`.Limit.authenticatedMail.rawValue == 1012)
    }
}
