#if (os(macOS) || os(Linux)) && !DEBUG
    import ASCII
    import Benchmark
    import CommonMark
    import GitHub_GFM
    import Testing

    extension Allocations {
        static let box = [Byte](utf8: "[x] a")

        @Test
        func `GitHub.GFM.Task.Start.open(_:after:in:) makes no allocation`() {
            Self.record("GitHub.GFM.Task.Start.open(_:after:in:)", expected: 0) {
                Benchmark.consume(GitHub.GFM.Task.Start().open(CommonMark.Extension.Line(Self.box.span), after: CommonMark.Extension.Line(Self.box.span), in: .item(isEmpty: true)))
            }
        }

        @Test
        func `GitHub.GFM.Task.Start.read(_:into:) makes no allocation`() {
            Self.record("GitHub.GFM.Task.Start.read(_:into:)", expected: 0) {
                var task = GitHub.GFM.Task(isChecked: true)
                Benchmark.consume(GitHub.GFM.Task.Start().read(CommonMark.Extension.Line(Self.box.span), into: &task))
            }
        }

        // CEILING: A block holds its extension node in storage of its own.
        @Test
        func `GitHub.GFM.Task.Start.finish(_:blocks:inlines:) gives the task`() {
            Self.record("GitHub.GFM.Task.Start.finish(_:blocks:inlines:)", expected: 1) {
                Benchmark.consume(
                    GitHub.GFM.Task.Start().finish(GitHub.GFM.Task(isChecked: true), blocks: CommonMark.Located([]), inlines: { _ in CommonMark.Located([]) })
                )
            }
        }
    }
#endif
