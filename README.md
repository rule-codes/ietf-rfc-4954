# ietf-rfc-4954

An independent implementation of IETF RFC 4954. Not affiliated with, endorsed by or certified by the IETF.

RFC 4954: signing in to a mail server over SMTP.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-4954", branch: "main")`
- `.product(name: "IETF RFC 4954", package: "ietf-rfc-4954")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `IETF RFC 4954` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_4954

- `IETF.RFC.4954` (enum)
- `IETF.RFC.4954.Answer` (enum)
- `IETF.RFC.4954.Auth` (struct)
- `IETF.RFC.4954.Auth.Error` (enum)
- `IETF.RFC.4954.Challenge` (struct)
- `IETF.RFC.4954.Challenge.Error` (enum)
- `IETF.RFC.4954.Line` (enum)
- `IETF.RFC.4954.Line.Error` (enum)
- `IETF.RFC.4954.Mechanism` (struct)
- `IETF.RFC.4954.Mechanism.Error` (enum)
- `IETF.RFC.4954.Response` (struct)
- `IETF.RFC.4954.Status` (enum)
- `IETF.RFC.4954.Submitter` (enum)
- `IETF.RFC.4954.Submitter.Error` (enum)
