import CommonMark
import GitHub_GFM

extension Specification {
    static func rendered(_ example: Example) -> String {
        switch example.applied {
        case "autolink":
            HTML.serialized(GitHub.GFM.document(example.markdown).blocks)

        case "tagfilter":
            GitHub.GFM.filtered(html: plain(example))

        default:
            plain(example)
        }
    }

    private static func plain(_ example: Example) -> String {
        HTML.serialized(CommonMark.Document(GitHub.GFM.parser.parse(example.markdown)).blocks)
    }
}
