import ASCII
import CommonMark
import Standard_Library_Extensions
import Standard_Library_Extensions_Span

extension GitHub.GFM.Table {
    static func isLineEnd(_ byte: Byte) -> Bool {
        byte == .ascii.lf || byte == .ascii.cr
    }

    static func isWhitespace(_ byte: Byte) -> Bool {
        byte == .ascii.space || byte == .ascii.tab || isLineEnd(byte)
    }

    static func trimmed(_ line: Span<Byte>, _ range: Range<Int>) -> Range<Int> {
        var start = range.lowerBound
        var end = range.upperBound
        while start < end, let byte = line.element(at: start), isWhitespace(byte) { start += 1 }
        while end > start, let byte = line.element(at: end &- 1), isWhitespace(byte) { end -= 1 }
        return Range(from: start, upTo: end)
    }

    static func row(_ line: Span<Byte>) -> Range<Int> {
        trimmed(line, 0..<line.count)
    }

    static func cells(_ line: CommonMark.Extension.Line) -> [CommonMark.Extension.Passage] {
        let bytes = line.bytes
        let row = row(bytes)
        var index = row.lowerBound
        if index < row.upperBound, bytes.element(at: index) == .ascii.verticalLine {
            index &+= 1
        }
        var cells: [CommonMark.Extension.Passage] = []
        var start = index
        while index < row.upperBound, let byte = bytes.element(at: index) {
            if byte == .ascii.backslash {
                index = min(index &+ 2, row.upperBound)
            } else if byte == .ascii.verticalLine {
                cells.append(cell(line, trimmed(bytes, Range(from: start, upTo: index))))
                index &+= 1
                start = index
            } else {
                index &+= 1
            }
        }
        if start < row.upperBound || cells.isEmpty {
            cells.append(cell(line, trimmed(bytes, Range(from: start, upTo: row.upperBound))))
        }
        return cells
    }

    static func cell(_ line: CommonMark.Extension.Line, _ range: Range<Int>) -> CommonMark.Extension.Passage {
        let bytes = line.bytes
        var cell = CommonMark.Extension.Passage()
        var start = range.lowerBound
        var index = start
        while index < range.upperBound {
            guard bytes.element(at: index) == .ascii.backslash, index &+ 1 < range.upperBound else {
                index &+= 1
                continue
            }
            if bytes.element(at: index &+ 1) == .ascii.verticalLine {
                if let part = line.part(Range(from: start, upTo: index)) { cell.append(part) }
                start = index &+ 1
            }
            index &+= 2
        }
        if let part = line.part(Range(from: start, upTo: range.upperBound)) { cell.append(part) }
        return cell
    }

    static func hasMarker(_ bytes: Span<Byte>) -> Bool {
        for index in bytes.indices where bytes[index] == .ascii.verticalLine || bytes[index] == .ascii.colon {
            return true
        }
        return false
    }

    static func alignments(_ line: CommonMark.Extension.Line) -> [Alignment?]? {
        guard hasMarker(line.bytes) else { return nil }
        var result: [Alignment?] = []
        for cell in cells(line) {
            var marker = ArraySlice(cell.bytes)
            let leading = marker.first == .ascii.colon
            let trailing = marker.count > 1 && marker.last == .ascii.colon
            if leading { marker = marker.dropFirst() }
            if trailing { marker = marker.dropLast() }
            guard !marker.isEmpty, marker.allSatisfy({ $0 == .ascii.hyphen }) else { return nil }
            let alignment: Alignment? =
                switch (leading, trailing) {
                case (true, true): .center
                case (true, false): .left
                case (false, true): .right
                case (false, false): nil
                }
            result.append(alignment)
        }
        return result
    }
}
