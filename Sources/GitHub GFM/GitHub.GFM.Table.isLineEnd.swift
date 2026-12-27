import ASCII
import CommonMark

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
        while start < end, isWhitespace(line[start]) { start += 1 }
        while end > start, isWhitespace(line[end - 1]) { end -= 1 }
        return start..<end
    }

    static func row(_ line: Span<Byte>) -> Range<Int> {
        trimmed(line, 0..<line.count)
    }

    static func cells(_ line: CommonMark.Extension.Line) -> [CommonMark.Extension.Passage] {
        let bytes = line.bytes
        let row = row(bytes)
        var index = row.lowerBound
        if index < row.upperBound, bytes[index] == .ascii.verticalLine {
            index += 1
        }
        var cells: [CommonMark.Extension.Passage] = []
        var start = index
        while index < row.upperBound {
            if bytes[index] == .ascii.backslash {
                index = min(index + 2, row.upperBound)
            } else if bytes[index] == .ascii.verticalLine {
                cells.append(cell(line, trimmed(bytes, start..<index)))
                index += 1
                start = index
            } else {
                index += 1
            }
        }
        if start < row.upperBound || cells.isEmpty {
            cells.append(cell(line, trimmed(bytes, start..<row.upperBound)))
        }
        return cells
    }

    static func cell(_ line: CommonMark.Extension.Line, _ range: Range<Int>) -> CommonMark.Extension.Passage {
        let bytes = line.bytes
        var cell = CommonMark.Extension.Passage()
        var start = range.lowerBound
        var index = start
        while index < range.upperBound {
            guard bytes[index] == .ascii.backslash, index + 1 < range.upperBound else {
                index += 1
                continue
            }
            if bytes[index + 1] == .ascii.verticalLine {
                if let part = line.part(start..<index) { cell.append(part) }
                start = index + 1
            }
            index += 2
        }
        if let part = line.part(start..<range.upperBound) { cell.append(part) }
        return cell
    }

    static func hasMarker(_ bytes: Span<Byte>) -> Bool {
        bytes.indices.contains { bytes[$0] == .ascii.verticalLine || bytes[$0] == .ascii.colon }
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
