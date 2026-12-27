import ASCII
public import Byte
public import IETF_RFC_5321

extension IETF.RFC.`4954` {

    @frozen public struct Auth: Hashable {

        public let mechanism: Mechanism

        public let initial: Response?

        public init(_ mechanism: Mechanism, initial: Response? = nil) {
            self.mechanism = mechanism
            self.initial = initial
        }
    }
}

extension IETF.RFC.`4954`.Auth {

    static let verb = "AUTH"

    public init(
        ascii bytes: some Swift::Collection<Byte>,
        limit: IETF.RFC.`5321`.Limit = .commandLine
    ) throws(Error) {
        var text: ArraySlice<Byte>
        do throws(IETF.RFC.`4954`.Line.Error) {
            text = try IETF.RFC.`4954`.content(of: bytes, limit: limit)
        } catch {
            throw .line(error)
        }
        while let last = text.last, last == ASCII.Code.space.byte || last == ASCII.Code.htab.byte {
            text.removeLast()
        }

        var words = text.split(separator: ASCII.Code.space.byte, omittingEmptySubsequences: false).makeIterator()
        guard let verb = words.next(), String(decoding: verb, as: UTF8.self).uppercased() == Self.verb else {
            throw .unrecognized
        }
        guard let name = words.next() else { throw .missingMechanism }
        let argument = words.next()
        guard words.next() == nil else { throw .unexpectedArgument }

        let mechanism: IETF.RFC.`4954`.Mechanism
        do throws(IETF.RFC.`4954`.Mechanism.Error) {
            mechanism = try .init(String(decoding: name, as: UTF8.self))
        } catch {
            throw .mechanism(error)
        }

        guard let word = argument else {
            self.init(mechanism)
            return
        }
        if word.elementsEqual([ASCII.Code.equalsSign.byte]) {
            self.init(mechanism, initial: .init([]))
            return
        }
        guard !word.isEmpty, let decoded = IETF.RFC.`4954`.decoded(word) else { throw .line(.encoding) }
        self.init(mechanism, initial: .init(decoded))
    }
}

extension [Byte] {

    public init(
        _ auth: IETF.RFC.`4954`.Auth,
        limit: IETF.RFC.`5321`.Limit = .commandLine
    ) throws(IETF.RFC.`4954`.Line.Error) {
        var text = "\(IETF.RFC.`4954`.Auth.verb) \(auth.mechanism)"
        if let initial = auth.initial {
            text += initial.bytes.isEmpty ? " =" : " \(IETF.RFC.`4954`.encoded(initial.bytes))"
        }
        self = try IETF.RFC.`4954`.line(text, limit: limit)
    }
}
