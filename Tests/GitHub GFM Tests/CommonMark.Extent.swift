import CommonMark
import Text

extension CommonMark.Extent {
    func text(in source: String) -> String {
        let start = Int(bitPattern: range.start)
        let end = Int(bitPattern: range.end)
        return String(decoding: Array(source.utf8)[start..<end], as: UTF8.self)
    }

    static func isOrdered(_ extents: [Self], in outer: Self?) -> Bool {
        var start = outer?.range.start
        for extent in extents {
            if let start, extent.range.start < start { return false }
            if let outer, outer.range.end < extent.range.end { return false }
            guard isOrdered(extent.children, in: extent) else { return false }
            start = extent.range.end
        }
        return true
    }
}
