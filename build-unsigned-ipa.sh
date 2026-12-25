#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
PROJECT="$ROOT/OpenGPT.xcodeproj"
DERIVED="$ROOT/build"
OUT="$ROOT/OpenGPT-unsigned.ipa"
APP="$DERIVED/Build/Products/Release-iphoneos/OpenGPT.app"

if ! command -v xcodebuild >/dev/null 2>&1; then
  echo "Ошибка: для сборки iOS-приложения нужен macOS и Xcode." >&2
  exit 1
fi

xcodebuild \
  -project "$PROJECT" \
  -scheme OpenGPT \
  -configuration Release \
  -sdk iphoneos \
  -derivedDataPath "$DERIVED" \
  CODE_SIGNING_ALLOWED=NO \
  clean build

if [ ! -d "$APP" ]; then
  echo "Ошибка: Xcode не создал OpenGPT.app." >&2
  exit 1
fi

TEMP="$ROOT/.ipa-staging"
rm -rf "$TEMP" "$OUT"
mkdir -p "$TEMP/Payload"
cp -R "$APP" "$TEMP/Payload/OpenGPT.app"
(
  cd "$TEMP"
  /usr/bin/zip -qry "$OUT" Payload
)
rm -rf "$TEMP"
echo "Готово: $OUT"
echo "Этот IPA собран без обычной подписи и предназначен для установки через совместимую версию TrollStore."
