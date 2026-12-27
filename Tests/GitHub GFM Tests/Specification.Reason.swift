extension Specification {
    enum Reason: String, CaseIterable {
        case nestedStrong = "The HTML writer of cmark-gfm writes no strong inside a strong; the parser keeps both, as CommonMark 0.29 does."
        case autolinkOff = "An example of CommonMark, which the specification runs without the autolink extension; the package applies all its extensions."
        case tagFilter = "The disallowed raw HTML extension filters HTML as it is written, and the package neither writes HTML nor offers that filter."
    }
}
