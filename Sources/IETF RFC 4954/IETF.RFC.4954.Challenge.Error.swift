public import IETF_RFC_5321

extension IETF.RFC.`4954`.Challenge {

    @frozen public enum Error: Swift::Error, Hashable {

        case code(_ code: IETF.RFC.`5321`.Reply.Code)

        case lines(_ count: Int)

        case encoding
    }
}
