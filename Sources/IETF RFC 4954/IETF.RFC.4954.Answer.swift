import ASCII
public import Byte
public import IETF_RFC_5321

extension IETF.RFC.`4954` {

    @frozen public enum Answer: Hashable {

        case response(Response)

        case cancel
    }
}

extension IETF.RFC.`4954`.Answer {

    static let star = ASCII.Code.asterisk.byte

    public init(
        ascii bytes: some Swift::Collection<Byte>,
        limit: IETF.RFC.`5321`.Limit = .authentication
    ) throws(IETF.RFC.`4954`.Line.Error) {
        let content = try IETF.RFC.`4954`.content(of: bytes, limit: limit)
        guard !content.elementsEqual([Self.star]) else {
            self = .cancel
            return
        }
        guard let decoded = IETF.RFC.`4954`.decoded(content) else { throw .encoding }
        self = .response(.init(decoded))
    }
}

extension [Byte] {

    public init(
        _ answer: IETF.RFC.`4954`.Answer,
        limit: IETF.RFC.`5321`.Limit = .authentication
    ) throws(IETF.RFC.`4954`.Line.Error) {
        let text: String =
            switch answer {
            case .response(let response): IETF.RFC.`4954`.encoded(response.bytes)
            case .cancel: "*"
            }
        self = try IETF.RFC.`4954`.line(text, limit: limit)
    }
}
