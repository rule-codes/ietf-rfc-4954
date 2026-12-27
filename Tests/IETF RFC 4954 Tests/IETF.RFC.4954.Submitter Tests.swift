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

    @Test
    func `a plus sign and an equals sign are written as two upper case hexadecimal digits`() throws {
        let submitter = try IETF.RFC.`4954`.Submitter.mailbox(.init("a+b=c/z@example.com"))

        #expect(try submitter.parameter().description == "AUTH=a+2Bb+3Dc/z@example.com")
        #expect(try IETF.RFC.`4954`.Submitter(submitter.parameter()) == submitter)
    }

    @Test
    func `each refusal of a parameter names its reason`() throws {
        let size = try IETF.RFC.`5321`.Parameter(.init("SIZE"), value: "100")
        let bare = try IETF.RFC.`5321`.Parameter(.init("AUTH"))
        let cut = try IETF.RFC.`5321`.Parameter(.init("AUTH"), value: "e+3")
        let local = try IETF.RFC.`5321`.Parameter(.init("AUTH"), value: "tim")

        #expect(throws: IETF.RFC.`4954`.Submitter.Error.keyword(size.keyword)) { try IETF.RFC.`4954`.Submitter(size) }
        #expect(throws: IETF.RFC.`4954`.Submitter.Error.encoding) { try IETF.RFC.`4954`.Submitter(bare) }
        #expect(throws: IETF.RFC.`4954`.Submitter.Error.encoding) { try IETF.RFC.`4954`.Submitter(cut) }
        #expect(throws: IETF.RFC.`4954`.Submitter.Error.mailbox(.missingAtSign)) { try IETF.RFC.`4954`.Submitter(local) }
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
