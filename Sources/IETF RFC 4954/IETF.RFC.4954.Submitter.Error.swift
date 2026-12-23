public import IETF_RFC_5321

extension IETF.RFC.`4954`.Submitter {

    @frozen public enum Error: Swift::Error, Hashable {

        case keyword(_ keyword: IETF.RFC.`5321`.Keyword)

        case encoding

        case mailbox(_ error: IETF.RFC.`5321`.Mailbox.Error)
    }
}
