#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import ISO_7064
    import Testing

    extension Allocations {
        @Test
        func `MOD_97_10 isValid`() {
            Self.record("ISO.`7064`.MOD_97_10.isValid(_:)", expected: 0) {
                Benchmark.consume(ISO.`7064`.MOD_97_10.isValid("3214282912345698765432161182"))
            }
        }

        @Test
        func `MOD_97_10 check`() {
            Self.record("ISO.`7064`.MOD_97_10.check(for:)", expected: 1) {
                do throws(ISO.`7064`.MOD_97_10.Error) {
                    Benchmark.consume(try ISO.`7064`.MOD_97_10.check(for: "3214282912345698765432161100"))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }
    }
#endif
