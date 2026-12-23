import ASCII
import Byte
public import IETF_RFC_5321

extension IETF.RFC.`4954` {

    @frozen public struct Mechanism: Hashable {

        public let name: String

        private init(known name: String) {
            self.name = name
        }

        public init(_ name: some StringProtocol) throws(Error) {
            let units = name.utf8
            guard !units.isEmpty else { throw .empty }
            guard units.count <= 20 else { throw .tooLong(units.count) }
            for unit in units {
                guard
                    ASCII.Classification.isAlphanumeric(unit) || unit == ASCII.Code.hyphen.underlying
                        || unit == ASCII.Code.underline.underlying
                else { throw .invalidByte(Byte(bitPattern: unit)) }
            }
            self.name = String(name).uppercased()
        }
    }
}

extension IETF.RFC.`4954`.Mechanism {

    public static let plain = Self(known: "PLAIN")

    private static let keyword = "AUTH"

    public static func offered(by offer: IETF.RFC.`5321`.Extension.Offer) -> [Self]? {
        guard let advertised = offer.extensions.first(where: { $0.keyword.description == keyword }) else { return nil }
        return advertised.parameters.compactMap { (name: String) -> Self? in
            do throws(Error) {
                return try Self(name)
            } catch {
                return nil
            }
        }
    }

    public static func line(
        offering mechanisms: [Self]
    ) throws(IETF.RFC.`5321`.Reply.Text.Error) -> IETF.RFC.`5321`.Reply.Text {
        try .init(mechanisms.reduce(into: keyword) { $0 += " \($1)" })
    }
}

extension IETF.RFC.`4954`.Mechanism: CustomStringConvertible {

    public var description: String {
        name
    }
}
