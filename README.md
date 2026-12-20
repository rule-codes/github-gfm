# github-gfm

Use this package when you parse Markdown with the extensions that GitHub Flavored Markdown 0.29 adds to CommonMark: tables, strikethrough, task list items and extended autolinks. Start from `GitHub.GFM.document(_:)`, or add `GitHub.GFM.starts` and `GitHub.GFM.delimiters` to your own `CommonMark.Parser` and pass its nodes through `GitHub.GFM.autolinked(_:)`.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/github-gfm", branch: "main")`
- `.product(name: "GitHub GFM", package: "github-gfm")`

## Products

- `GitHub GFM` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Laws

- Every example of the GFM Spec 0.29 for tables, task list items, strikethrough and extended autolinks parses to the example's HTML.
- A table starts on a delimiter row whose cells hold hyphens with an optional colon on either side, when the last line of the open paragraph has as many cells. A delimiter row without a pipe or a colon is a setext underline. The table ends at a blank line or at the start of another block. A row with fewer cells gets empty cells; cells past the header's count are dropped. `\|` is a pipe in a cell, also inside code.
- A task is the first block of a list item whose first line starts with `[ ]`, `[x]` or `[X]` followed by a space, a tab or the end of the line. The rest of the line is the item's paragraph.
- Strikethrough is a run of one or two tildes, closed by a run of the same length. A longer run is text.
- `GitHub.GFM.autolinked(_:)` links `www.`, `http://`, `https://` and `ftp://` followed by a valid domain, and email addresses, in text outside links and images, in strikethrough and in table cells. A `www.` link gets `http://`; an email gets `mailto:`.
