set -euo pipefail

# dump-symbol-graph also extracts the test package module, so the tests must be built first.
swift build --build-tests
swift package dump-symbol-graph
graphs=$(find .build -path '*/symbolgraph/SwiftTestCommonsMacros.symbols.json' -print -quit)
test -n "$graphs"
# DocC rejects a second main module, so pass it only the library's graphs.
library_graphs=.build/library-symbol-graphs
rm -rf "$library_graphs"
mkdir -p "$library_graphs"
cp "$(dirname "$graphs")"/SwiftTestCommonsMacros{,@*}.symbols.json "$library_graphs" 2>/dev/null || true
test -s "$library_graphs/SwiftTestCommonsMacros.symbols.json"
site=.build/pages
xcrun docc convert Sources/SwiftTestCommonsMacros/SwiftTestCommonsMacros.docc \
    --additional-symbol-graph-dir "$library_graphs" \
    --hosting-base-path SwiftTestCommonsMacros \
    --transform-for-static-hosting \
    --warnings-as-errors \
    --output-path "$site"
for page in swifttestcommonsmacros swifttestcommonsmacros/firstexpansion swifttestcommonsmacros/checkfixits; do
    test -s "$site/documentation/$page/index.html"
done
cat > "$site/index.html" <<'HTML'
<!doctype html>
<html lang="en">
<meta charset="utf-8">
<title>SwiftTestCommonsMacros</title>
<meta http-equiv="refresh" content="0; url=documentation/swifttestcommonsmacros/">
<a href="documentation/swifttestcommonsmacros/">Open the documentation</a>
</html>
HTML
