import Foundation

/// Reads example code out of the page source files themselves.
///
/// `Catalog/Pages/` is compiled into the app AND shipped verbatim as the
/// `Pages/` folder resource (see `project.yml`). An `Example` passes its
/// caller's `#filePath`; this maps that path to the bundled copy, finds the
/// region marked
///
/// ```swift
/// // example: Primary
/// Button("Save", action: save)
///     .buttonStyle(.imPrimary)
/// // end example
/// ```
///
/// and returns its lines, dedented. Because the region is ordinary compiled
/// code, what the page shows is exactly what runs. A missing file or region
/// is an assertion failure in Debug, so drift can't go unnoticed.
///
/// Rules: marker lines are `// example: <id>` and `// end example` on their
/// own lines; ids are unique per file; regions may nest (inner marker lines
/// are dropped from the outer region). Each file is read and parsed once.
@MainActor
enum SourceRegions {
    private static var cache: [String: [String: String]] = [:]

    /// The dedented code of region `id` in the page file at `filePath`
    /// (a `#filePath` inside `Catalog/Pages/`).
    static func code(_ id: String, in filePath: String) -> String {
        let relativePath = pagesRelativePath(filePath)
        let regions = regions(inFile: relativePath)
        guard let code = regions[id] else {
            assertionFailure("No `// example: \(id)` region in Pages/\(relativePath). Regions found: \(regions.keys.sorted())")
            return "// Missing example region “\(id)” in \(relativePath)"
        }
        return code
    }

    private static func pagesRelativePath(_ filePath: String) -> String {
        guard let range = filePath.range(of: "/Catalog/Pages/", options: .backwards) else {
            assertionFailure("Examples must live under Demo/Sources/Catalog/Pages/; got \(filePath)")
            return filePath
        }
        return String(filePath[range.upperBound...])
    }

    private static func regions(inFile relativePath: String) -> [String: String] {
        if let cached = cache[relativePath] { return cached }
        let parsed = parse(load(relativePath))
        cache[relativePath] = parsed
        return parsed
    }

    private static func load(_ relativePath: String) -> String {
        guard
            let url = Bundle.main.resourceURL?.appending(path: "Pages").appending(path: relativePath),
            let source = try? String(contentsOf: url, encoding: .utf8)
        else {
            assertionFailure("Page source Pages/\(relativePath) is not in the app bundle — regenerate the project (xcodegen generate) so the Pages folder resource includes it")
            return ""
        }
        return source
    }

    private static let startMarker = "// example:"
    private static let endMarker = "// end example"

    /// Splits a source file into `id → dedented code` for every region.
    static func parse(_ source: String) -> [String: String] {
        var open: [(id: String, lines: [Substring])] = []
        var regions: [String: String] = [:]

        for line in source.split(separator: "\n", omittingEmptySubsequences: false) {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix(startMarker) {
                let id = trimmed.dropFirst(startMarker.count).trimmingCharacters(in: .whitespaces)
                assert(!id.isEmpty, "`// example:` marker without an id")
                open.append((id, []))
            } else if trimmed == endMarker {
                guard let region = open.popLast() else {
                    assertionFailure("`// end example` without a matching `// example:`")
                    continue
                }
                assert(regions[region.id] == nil, "Duplicate example region id '\(region.id)'")
                regions[region.id] = dedent(region.lines)
            } else {
                for index in open.indices {
                    open[index].lines.append(line)
                }
            }
        }
        assert(open.isEmpty, "Unclosed example region(s): \(open.map(\.id))")
        return regions
    }

    /// Strips the common leading indentation and surrounding blank lines.
    private static func dedent(_ lines: [Substring]) -> String {
        var lines = lines
        while let first = lines.first, first.allSatisfy(\.isWhitespace) { lines.removeFirst() }
        while let last = lines.last, last.allSatisfy(\.isWhitespace) { lines.removeLast() }

        let indent = lines
            .filter { !$0.allSatisfy(\.isWhitespace) }
            .map { $0.prefix(while: { $0 == " " }).count }
            .min() ?? 0

        return lines
            .map { line in
                line.allSatisfy(\.isWhitespace) ? "" : String(line.dropFirst(indent))
            }
            .joined(separator: "\n")
    }
}
