import ASCII
import Standard_Library_Extensions
import Standard_Library_Extensions_Span

extension GitHub.GFM {
    public static func filtered(html: String) -> String {
        let bytes = [Byte](utf8: html)
        var result: [Byte] = []
        result.reserveCapacity(bytes.count)
        for index in bytes.indices {
            if bytes[index] == .ascii.lessThanSign, isDisallowed(bytes, after: index) {
                result.append(contentsOf: escapedLessThanSign)
            } else {
                result.append(bytes[index])
            }
        }
        return String(decoding: result, as: UTF8.self)
    }
}

extension GitHub.GFM {
    static let escapedLessThanSign = [Byte](utf8: "&lt;")

    static let disallowed = [
        "iframe", "noembed", "noframes", "plaintext", "script", "style", "textarea", "title", "xmp",
    ].map { [Byte](utf8: $0) }

    static func isDisallowed(_ bytes: [Byte], after index: Int) -> Bool {
        var start = index &+ 1
        if start < bytes.count, bytes[start] == .ascii.solidus { start &+= 1 }
        return disallowed.contains { name in
            let end = start &+ name.count
            guard end <= bytes.count else { return false }
            for offset in name.indices where lowercased(bytes[start &+ offset]) != name[offset] {
                return false
            }
            guard end < bytes.count else { return true }
            let next = bytes[end]
            return next == .ascii.greaterThanSign || next == .ascii.solidus
                || ASCII.Classification.isWhitespace(next.bitPattern)
        }
    }

    static func lowercased(_ byte: Byte) -> Byte {
        guard ASCII.Classification.isUppercase(byte.bitPattern) else { return byte }
        return ASCII.Code(unchecked: byte).lowercased().byte
    }
}
