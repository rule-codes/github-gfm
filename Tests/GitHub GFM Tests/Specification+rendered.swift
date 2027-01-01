import CommonMark
import GitHub_GFM

extension Specification {
    static func rendered(_ example: Example) -> String {
        let html = HTML.serialized(GitHub.GFM.document(example.markdown).blocks)
        return example.section.hasPrefix("Disallowed Raw HTML") ? GitHub.GFM.filtered(html: html) : html
    }
}
