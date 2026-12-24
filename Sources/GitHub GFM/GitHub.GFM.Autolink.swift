import ASCII
import CommonMark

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
                if link.range.lowerBound > start {
                    let range = start..<link.range.lowerBound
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
        for index in start..<bytes.count {
            if let link = web(bytes, at: index) {
                return (link.scheme, index..<link.end)
            }
            if bytes[index] == .ascii.commercialAt, let range = email(bytes, at: index, from: start) {
                return ("mailto:", range)
            }
        }
        return nil
    }

    static func slice(_ text: String, _ range: Range<Int>) -> String {
        String(Substring(text.utf8.dropFirst(range.lowerBound).prefix(range.count)))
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
        guard index > 0 else { return true }
        switch bytes[index - 1] {
        case .ascii.asterisk, .ascii.underscore, .ascii.tilde, .ascii.leftParenthesis: return true
        default: return isSpace(bytes[index - 1])
        }
    }

    static let www = [Byte](utf8: "www.")
    static let http = [Byte](utf8: "http://")
    static let https = [Byte](utf8: "https://")
    static let ftp = [Byte](utf8: "ftp://")

    static func has(_ bytes: borrowing Span<Byte>, _ prefix: [Byte], at index: Int) -> Bool {
        guard index + prefix.count <= bytes.count else { return false }
        for offset in prefix.indices where bytes[index + offset] != prefix[offset] {
            return false
        }
        return true
    }

    static func web(_ bytes: borrowing Span<Byte>, at index: Int) -> (scheme: String, end: Int)? {
        let scheme: String
        let host: Int
        switch bytes[index] {
        case .ascii.w where has(bytes, www, at: index):
            scheme = "http://"
            host = index

        case .ascii.h where has(bytes, http, at: index):
            scheme = ""
            host = index + 7

        case .ascii.h where has(bytes, https, at: index):
            scheme = ""
            host = index + 8

        case .ascii.f where has(bytes, ftp, at: index):
            scheme = ""
            host = index + 6

        default:
            return nil
        }
        guard starts(bytes, at: index), let domain = domain(bytes, from: host) else { return nil }
        var end = domain
        while end < bytes.count, !isSpace(bytes[end]), bytes[end] != .ascii.lessThanSign {
            end += 1
        }
        end = trimmed(bytes, index..<end)
        guard end > host else { return nil }
        return (scheme, end)
    }

    static func domain(_ bytes: borrowing Span<Byte>, from start: Int) -> Int? {
        var periods = 0
        var underscores = (last: false, previous: false)
        var index = start
        while index < bytes.count {
            let byte = bytes[index]
            if byte == .ascii.period {
                periods += 1
                underscores = (false, underscores.last)
            } else if byte == .ascii.underscore {
                underscores.last = true
            } else if !(isAlphanumeric(byte) || byte == .ascii.hyphen || byte.bitPattern >= 0x80) {
                break
            }
            index += 1
        }
        guard index > start, periods > 0, !underscores.last, !underscores.previous else { return nil }
        return index
    }

    static func trimmed(_ bytes: borrowing Span<Byte>, _ range: Range<Int>) -> Int {
        var end = range.upperBound
        while end > range.lowerBound {
            let byte = bytes[end - 1]
            switch byte {
            case .ascii.questionMark, .ascii.exclamationMark, .ascii.period, .ascii.comma, .ascii.colon,
                .ascii.asterisk, .ascii.underscore, .ascii.tilde:
                end -= 1

            case .ascii.semicolon:
                var start = end - 1
                while start > range.lowerBound, isAlphanumeric(bytes[start - 1]) { start -= 1 }
                if start < end - 1, start > range.lowerBound, bytes[start - 1] == .ascii.ampersand {
                    end = start - 1
                } else {
                    end -= 1
                }

            case .ascii.rightParenthesis:
                var opening = 0
                var closing = 0
                for index in range.lowerBound..<end {
                    if bytes[index] == .ascii.leftParenthesis { opening += 1 }
                    if bytes[index] == .ascii.rightParenthesis { closing += 1 }
                }
                guard closing > opening else { return end }
                end -= 1

            default:
                return end
            }
        }
        return end
    }

    static func email(_ bytes: borrowing Span<Byte>, at index: Int, from floor: Int) -> Range<Int>? {
        var start = index
        while start > floor, isLocal(bytes[start - 1]) { start -= 1 }
        guard start < index else { return nil }
        var end = index + 1
        var periods = 0
        while end < bytes.count {
            let byte = bytes[end]
            if byte == .ascii.period {
                guard end + 1 < bytes.count, isDomain(bytes[end + 1]) else { break }
                periods += 1
            } else if !isDomain(byte) {
                break
            }
            end += 1
        }
        guard end > index + 1, periods > 0 else { return nil }
        let last = bytes[end - 1]
        guard last != .ascii.hyphen, last != .ascii.underscore else { return nil }
        return start..<end
    }

    static func isLocal(_ byte: Byte) -> Bool {
        isAlphanumeric(byte) || byte == .ascii.period || byte == .ascii.hyphen || byte == .ascii.underscore
            || byte == .ascii.plusSign
    }

    static func isDomain(_ byte: Byte) -> Bool {
        isAlphanumeric(byte) || byte == .ascii.hyphen || byte == .ascii.underscore
    }
}
