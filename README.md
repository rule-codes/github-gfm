# github-gfm

Not affiliated with or endorsed by GitHub.

Use this package when code parses or renders GitHub Flavored Markdown's extensions to CommonMark: tables, strikethrough, task list items and autolinks.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/github-gfm", branch: "main")`
- `.product(name: "GitHub GFM", package: "github-gfm")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `GitHub GFM` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### GitHub_GFM

- `GitHub.GFM` (enum)
- `GitHub.GFM.Strikethrough` (struct)
- `GitHub.GFM.Strikethrough.Delimiter` (struct)
- `GitHub.GFM.Table` (struct)
- `GitHub.GFM.Table.Alignment` (enum)
- `GitHub.GFM.Table.Row` (struct)
- `GitHub.GFM.Table.Start` (struct)
- `GitHub.GFM.Table.Start.State` (struct)
- `GitHub.GFM.Task` (struct)
- `GitHub.GFM.Task.Start` (struct)
