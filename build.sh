#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"; ROOT="$PWD"
SDK="$HOME/workspace/wenxue-jingxuan-app/tools/sdk"; BT="$SDK/build-tools/34.0.0"
AJAR="$SDK/platforms/android-34/android.jar"; OUT="$PWD/build"
export PATH="$HOME/workspace/wenxue-jingxuan-app/tools/jdk/bin:$PATH"
rm -rf "$OUT"; mkdir -p "$OUT/classes" "$OUT/dex"
"$BT/aapt2" compile --dir res -o "$OUT/res.zip"
"$BT/aapt2" link -o "$OUT/unsigned.apk" -I "$AJAR" --manifest AndroidManifest.xml -A assets "$OUT/res.zip" --java "$OUT/gen" --min-sdk-version 26 --target-sdk-version 34
find src "$OUT/gen" -name "*.java" > "$OUT/sources.txt"
javac -encoding UTF-8 -source 17 -target 17 -cp "$AJAR" -d "$OUT/classes" @"$OUT/sources.txt"
"$BT/d8" --lib "$AJAR" --min-api 26 --output "$OUT/dex" $(find "$OUT/classes" -name "*.class")
cd "$OUT"; zip -q unsigned.apk -j dex/classes.dex
"$BT/zipalign" -f 4 unsigned.apk aligned.apk
if [ ! -f "$ROOT/release.keystore" ]; then
 keytool -genkeypair -keystore "$ROOT/release.keystore" -alias ajin -keyalg RSA -keysize 2048 -validity 10000 -storepass ajinstudio -keypass ajinstudio -dname "CN=Ajin Studio, O=Ajin, C=CN"
fi
"$BT/apksigner" sign --ks "$ROOT/release.keystore" --ks-pass pass:ajinstudio --key-pass pass:ajinstudio --out "$ROOT/ajin-tv-v0.1.apk" aligned.apk
"$BT/apksigner" verify --verbose "$ROOT/ajin-tv-v0.1.apk"
"$BT/aapt2" dump badging "$ROOT/ajin-tv-v0.1.apk" | head -5
ls -lh "$ROOT/ajin-tv-v0.1.apk"; echo BUILD_OK
