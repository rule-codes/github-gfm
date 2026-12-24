#if (os(macOS) || os(Linux)) && !DEBUG
    import ASCII
    import Benchmark
    import CommonMark
    import GitHub_GFM
    import Testing

    extension Allocations {
        static let head = [Byte](utf8: "a")
        static let row = [Byte](utf8: ":-")
        static let table = GitHub.GFM.Table.Start().open(CommonMark.Extension.Line(row.span), after: CommonMark.Extension.Line(head.span), in: .document)!.state

        @Test
        func `GitHub.GFM.Table.Start.open(_:after:in:) makes no allocation at a line that is no delimiter row`() {
            Self.record("GitHub.GFM.Table.Start.open(_:after:in:)", expected: 0) {
                Benchmark.consume(GitHub.GFM.Table.Start().open(CommonMark.Extension.Line(Self.head.span), after: CommonMark.Extension.Line(Self.head.span), in: .document))
            }
        }

        // CEILING: A row keeps its cells, each in its own storage, in the array of rows.
        @Test
        func `GitHub.GFM.Table.Start.read(_:into:) keeps the row`() {
            Self.record("GitHub.GFM.Table.Start.read(_:into:)", expected: 3) {
                var table = Self.table
                Benchmark.consume(GitHub.GFM.Table.Start().read(CommonMark.Extension.Line(Self.head.span), into: &table))
            }
        }

        // CEILING: The table keeps its rows and their cells, and a block holds its node in storage of its own.
        @Test
        func `GitHub.GFM.Table.Start.finish(_:blocks:inlines:) gives the table`() {
            Self.record("GitHub.GFM.Table.Start.finish(_:blocks:inlines:)", expected: 2) {
                Benchmark.consume(GitHub.GFM.Table.Start().finish(Self.table, blocks: CommonMark.Located([]), inlines: { _ in CommonMark.Located([]) }))
            }
        }
    }
#endif
