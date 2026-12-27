import ASCII
import CommonMark
import Standard_Library_Extensions
import Standard_Library_Extensions_Span

extension GitHub.GFM {
    enum Autolink {}
}

extension GitHub.GFM.Autolink {
    static func isLinked(_ text: String) -> Bool {
        text.utf8.span.bytes { next($0, from: 0) != nil }
    }

    static func parts(_ text: String) -> [Part]? {
        text.utf8.span.bytes { bytes in
            var result: [Part] = []
            var start = 0
            while let link = next(bytes, from: start) {
                let end = link.range.lowerBound
                if end > start {
                    let range = start..<end
                    result.append(Part(range: range, text: slice(text, range)))
                }
                let content = slice(text, link.range)
                result.append(Part(range: link.range, text: content, destination: link.scheme + content))
                start = link.range.upperBound
            }
            guard start > 0 else { return nil }
            if start < bytes.count {
                result.append(Part(range: start..<bytes.count, text: slice(text, start..<bytes.count)))
            }
            return result
        }
    }

    static func next(_ bytes: borrowing Span<Byte>, from start: Int) -> (scheme: String, range: Range<Int>)? {
        var index = start
        while let byte = bytes.element(at: index) {
            if let link = web(bytes, at: index) {
                return (link.scheme, Range(from: index, upTo: link.end))
            }
            if byte == .ascii.commercialAt, let range = email(bytes, at: index, from: start) {
                return ("mailto:", range)
            }
            index &+= 1
        }
        return nil
    }

    static func slice(_ text: String, _ range: Range<Int>) -> String {
        String(Substring(text.utf8.dropFirst(max(0, range.lowerBound)).prefix(range.count)))
    }
}

extension GitHub.GFM.Autolink {
    static func isAlphanumeric(_ byte: Byte) -> Bool {
        ASCII.Classification.isAlphanumeric(byte.bitPattern)
    }

    static func isSpace(_ byte: Byte) -> Bool {
        ASCII.Classification.isWhitespace(byte.bitPattern)
    }

    static func starts(_ bytes: borrowing Span<Byte>, at index: Int) -> Bool {
        guard let byte = bytes.element(at: index &- 1) else { return true }
        switch byte {
        case .ascii.asterisk, .ascii.underscore, .ascii.tilde, .ascii.leftParenthesis: return true
        default: return isSpace(byte)
        }
    }

    static let www = [Byte](utf8: "www.")
    static let http = [Byte](utf8: "http://")
    static let https = [Byte](utf8: "https://")
    static let ftp = [Byte](utf8: "ftp://")

    static func has(_ bytes: borrowing Span<Byte>, _ prefix: [Byte], at index: Int) -> Bool {
        for offset in prefix.indices where bytes.element(at: index &+ offset) != prefix[offset] {
            return false
        }
        return true
    }

    static func web(_ bytes: borrowing Span<Byte>, at index: Int) -> (scheme: String, end: Int)? {
        let scheme: String
        let host: Int
        switch bytes.element(at: index) {
        case .ascii.w where has(bytes, www, at: index):
            scheme = "http://"
            host = index

        case .ascii.h where has(bytes, http, at: index):
            scheme = ""
            host = index &+ 7

        case .ascii.h where has(bytes, https, at: index):
            scheme = ""
            host = index &+ 8

        case .ascii.f where has(bytes, ftp, at: index):
            scheme = ""
            host = index &+ 6

        default:
            return nil
        }
        guard starts(bytes, at: index), let domain = domain(bytes, from: host) else { return nil }
        var end = domain
        while let byte = bytes.element(at: end), !isSpace(byte), byte != .ascii.lessThanSign {
            end &+= 1
        }
        end = trimmed(bytes, Range(from: index, upTo: end))
        guard end > host else { return nil }
        return (scheme, end)
    }

    static func domain(_ bytes: borrowing Span<Byte>, from start: Int) -> Int? {
        var periods = 0
        var underscores = (last: false, previous: false)
        var index = start
        while let byte = bytes.element(at: index) {
            if byte == .ascii.period {
                periods += 1
                underscores = (false, underscores.last)
            } else if byte == .ascii.underscore {
                underscores.last = true
            } else if !(isAlphanumeric(byte) || byte == .ascii.hyphen || byte.bitPattern >= 0x80) {
                break
            }
            index &+= 1
        }
        guard periods > 0, !underscores.last, !underscores.previous else { return nil }
        return index
    }

    static func trimmed(_ bytes: borrowing Span<Byte>, _ range: Range<Int>) -> Int {
        var end = range.upperBound
        while let shorter = shortened(bytes, Range(from: range.lowerBound, upTo: end)) { end = shorter }
        return end
    }

    static func shortened(_ bytes: borrowing Span<Byte>, _ range: Range<Int>) -> Int? {
        let last = range.upperBound &- 1
        switch bytes.element(at: last) {
        case .ascii.questionMark, .ascii.exclamationMark, .ascii.period, .ascii.comma, .ascii.colon,
            .ascii.asterisk, .ascii.underscore, .ascii.tilde:
            return last

        case .ascii.semicolon:
            var start = last
            while let byte = bytes.element(at: start &- 1), isAlphanumeric(byte) { start &-= 1 }
            let isEntity = start < last && bytes.element(at: start &- 1) == .ascii.ampersand
            return isEntity ? start &- 1 : last

        case .ascii.rightParenthesis:
            var opening = 0
            var closing = 0
            for index in range {
                if bytes.element(at: index) == .ascii.leftParenthesis { opening += 1 }
                if bytes.element(at: index) == .ascii.rightParenthesis { closing += 1 }
            }
            return closing > opening ? last : nil

        default:
            return nil
        }
    }

    static func email(_ bytes: borrowing Span<Byte>, at index: Int, from floor: Int) -> Range<Int>? {
        var start = index
        while start > floor, let byte = bytes.element(at: start &- 1), isLocal(byte) { start -= 1 }
        guard start < index else { return nil }
        var end = index &+ 1
        var periods = 0
        while let byte = bytes.element(at: end) {
            if byte == .ascii.period {
                guard let next = bytes.element(at: end &+ 1), isDomain(next) else { break }
                periods += 1
            } else if !isDomain(byte) {
                break
            }
            end &+= 1
        }
        guard periods > 0 else { return nil }
        let last = bytes.element(at: end &- 1)
        guard last != .ascii.hyphen, last != .ascii.underscore else { return nil }
        return Range(from: start, upTo: end)
    }

    static func isLocal(_ byte: Byte) -> Bool {
        isAlphanumeric(byte) || byte == .ascii.period || byte == .ascii.hyphen || byte == .ascii.underscore
            || byte == .ascii.plusSign
    }

    static func isDomain(_ byte: Byte) -> Bool {
        isAlphanumeric(byte) || byte == .ascii.hyphen || byte == .ascii.underscore
    }
}
