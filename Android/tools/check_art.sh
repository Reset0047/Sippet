#!/bin/sh
# Makes sure that Art.java still draws exactly the same pictures as Resources/art.js. Needs Node and Java.
set -e
cd "$(dirname "$0")"
out=$(mktemp -d)
javac -d "$out" ../app/src/main/java/com/reset/sippet/Look.java ../app/src/main/java/com/reset/sippet/Art.java ArtCheck.java
java -cp "$out" ArtCheck > "$out/java.txt"
node art_check.js > "$out/js.txt"
diff "$out/js.txt" "$out/java.txt" > "$out/diff.txt" || { head -20 "$out/diff.txt"; echo "Art.java and art.js draw different pictures"; exit 1; }
echo "$(wc -l < "$out/js.txt") pictures are identical"
