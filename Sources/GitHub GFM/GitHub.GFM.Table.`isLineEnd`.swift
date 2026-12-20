import ASCII

extension GitHub.GFM.Table {
    static func isLineEnd(_ byte: Byte) -> Bool {
        byte == .ascii.lf || byte == .ascii.cr
    }

    static func isWhitespace(_ byte: Byte) -> Bool {
        byte == .ascii.space || byte == .ascii.tab || isLineEnd(byte)
    }

    static func trimmed(_ bytes: ArraySlice<Byte>) -> ArraySlice<Byte> {
        var start = bytes.startIndex
        var end = bytes.endIndex
        while start < end, isWhitespace(bytes[start]) { start += 1 }
        while end > start, isWhitespace(bytes[end - 1]) { end -= 1 }
        return bytes[start..<end]
    }

    static func cells(_ line: ArraySlice<Byte>) -> [[Byte]] {
        var row = trimmed(line)
        if row.first == .ascii.verticalLine {
            row = row.dropFirst()
        }
        var cells: [[Byte]] = []
        var cell: [Byte] = []
        var index = row.startIndex
        var isOpen = false
        while index < row.endIndex {
            let byte = row[index]
            if byte == .ascii.backslash, index + 1 < row.endIndex {
                let next = row[index + 1]
                if next != .ascii.verticalLine {
                    cell.append(byte)
                }
                cell.append(next)
                index += 2
                isOpen = true
            } else if byte == .ascii.verticalLine {
                cells.append(Array(trimmed(cell[...])))
                cell.removeAll(keepingCapacity: true)
                index += 1
                isOpen = false
            } else {
                cell.append(byte)
                index += 1
                isOpen = isOpen || !isWhitespace(byte)
            }
        }
        if isOpen || cells.isEmpty {
            cells.append(Array(trimmed(cell[...])))
        }
        return cells
    }

    static func alignments(_ line: ArraySlice<Byte>) -> [Alignment?]? {
        let row = trimmed(line)
        guard row.contains(.ascii.verticalLine) || row.contains(.ascii.colon) else { return nil }
        var result: [Alignment?] = []
        for cell in cells(row) {
            var marker = cell[...]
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
