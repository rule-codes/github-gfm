import Foundation
import Testing

#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif

extension Specification {
    enum Document {}
}

extension Specification.Document {
    static let repository = "https://github.com/github/cmark-gfm"
    static let commit = "7fe8904ee31fa24b772ae565c4908b1394850de6"
    static let licence = "CC-BY-SA-4.0, so the file is fetched when the test runs and is not copied here"
    static let address = "https://raw.githubusercontent.com/github/cmark-gfm/\(commit)/test/spec.txt"

    static func text() async throws -> String {
        let url = try #require(URL(string: address))
        let (data, response) = try await URLSession.shared.data(from: url)
        try #require((response as? HTTPURLResponse)?.statusCode == 200)
        return String(decoding: data, as: UTF8.self)
    }

    static func examples(of text: String) -> [Example] {
        let fence = String(repeating: "`", count: 32)
        var examples: [Example] = []
        var section: Substring = ""
        var applied: String?
        var markdown = ""
        var html = ""
        var part: Part = .prose
        for line in text.split(separator: "\n", omittingEmptySubsequences: false) {
            switch part {
            case .prose:
                if line.hasPrefix(fence + " example") {
                    part = .markdown
                    applied = line.dropFirst(fence.count + " example".count).split(separator: " ").first.map(String.init)
                } else if line.hasPrefix("#") {
                    section = line.drop { $0 == "#" || $0 == " " }
                }

            case .markdown:
                if line == "." {
                    part = .html
                } else {
                    markdown += line.replacing("→", with: "\t") + "\n"
                }

            case .html:
                if line == fence {
                    examples.append(
                        .init(number: examples.count + 1, section: String(section), markdown: markdown, html: html, applied: applied)
                    )
                    markdown = ""
                    html = ""
                    part = .prose
                } else {
                    html += line.replacing("→", with: "\t") + "\n"
                }
            }
        }
        return examples
    }
}
