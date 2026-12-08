#!/usr/bin/env bash
# Build the signed PhysLab Android APK without Gradle / Android Studio.
# Requirements: JDK 17+, Android SDK platform 34 + build-tools 34.0.0, zip.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SDK="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-/root/android-sdk}}"
BT="$SDK/build-tools/34.0.0"
AJAR="$SDK/platforms/android-34/android.jar"
OUT="$ROOT/build"
STORE_PASS="${PHYSLAB_STORE_PASS:-physlab2026}"

if [ ! -x "$BT/aapt2" ] || [ ! -f "$AJAR" ]; then
  echo "ERROR: Android SDK platform 34 / build-tools 34.0.0 not found at $SDK" >&2
  exit 1
fi

rm -rf "$OUT"
mkdir -p "$OUT/compiled" "$OUT/gen" "$OUT/classes" "$OUT/dex"

echo "[1/6] Compiling resources..."
"$BT/aapt2" compile --dir "$ROOT/android/res" -o "$OUT/compiled/res.zip"

echo "[2/6] Linking manifest and resources..."
"$BT/aapt2" link \
  -o "$OUT/unsigned.apk" \
  -I "$AJAR" \
  --manifest "$ROOT/android/AndroidManifest.xml" \
  -R "$OUT/compiled/res.zip" \
  --java "$OUT/gen" \
  --min-sdk-version 24 \
  --target-sdk-version 34 \
  --version-code 1 \
  --version-name 1.3.0 \
  --auto-add-overlay

echo "[3/6] Compiling Java sources..."
find "$ROOT/android/java" "$OUT/gen" -name '*.java' -print > "$OUT/sources.txt"
javac -encoding UTF-8 -source 8 -target 8 -Xlint:-options \
  -cp "$AJAR" -d "$OUT/classes" @"$OUT/sources.txt"

echo "[4/6] Dexing..."
find "$OUT/classes" -name '*.class' -print > "$OUT/classes.txt"
"$BT/d8" --lib "$AJAR" --output "$OUT/dex" @"$OUT/classes.txt"

echo "[5/6] Packaging assets and dex..."
cp "$OUT/unsigned.apk" "$OUT/full.apk"
( cd "$OUT/dex" && zip -q -X "$OUT/full.apk" classes.dex )
( cd "$ROOT/android" && zip -q -X -r "$OUT/full.apk" assets/physlab )

echo "[6/6] Signing APK..."
KS="$ROOT/release.jks"
if [ ! -f "$KS" ]; then
  keytool -genkeypair -keystore "$KS" -alias physlab \
    -keyalg RSA -keysize 2048 -validity 10000 \
    -storepass "$STORE_PASS" -keypass "$STORE_PASS" \
    -dname "CN=PhysLab Android Build, OU=Open Source, O=PhysLab, L=Shanghai, ST=Shanghai, C=CN" \
    >/dev/null 2>&1
fi

"$BT/apksigner" sign \
  --ks "$KS" --ks-key-alias physlab \
  --ks-pass "pass:$STORE_PASS" --key-pass "pass:$STORE_PASS" \
  --v1-signing-enabled true --v2-signing-enabled true --v3-signing-enabled true \
  --out "$OUT/physlab-v1.3.0.apk" "$OUT/full.apk"

"$BT/apksigner" verify --verbose "$OUT/physlab-v1.3.0.apk"
cp "$OUT/physlab-v1.3.0.apk" "$ROOT/physlab-v1.3.0.apk"
echo "BUILD_OK: $ROOT/physlab-v1.3.0.apk ($(du -h "$ROOT/physlab-v1.3.0.apk" | cut -f1))"
