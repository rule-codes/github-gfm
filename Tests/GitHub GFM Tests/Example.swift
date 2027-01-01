import Testing

struct Example: Sendable, CustomTestStringConvertible {
    let number: Int
    let section: String
    let markdown: String
    let html: String
    var applied: String?

    var testDescription: String { "\(number) \(section)" }
}

enum Specification {}
