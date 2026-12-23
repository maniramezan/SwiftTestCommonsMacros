set -euo pipefail

swift package dump-symbol-graph
graphs=$(find .build -path '*/symbolgraph/SwiftTestCommonsMacros.symbols.json' -print -quit)
test -n "$graphs"
site=.build/pages
xcrun docc convert Sources/SwiftTestCommonsMacros/SwiftTestCommonsMacros.docc \
    --additional-symbol-graph-dir "$(dirname "$graphs")" \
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
