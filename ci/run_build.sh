#!/usr/bin/env bash
#
# 잇다 iOS 앱 — 서명 없는 IPA 빌드 스크립트
# GitHub Actions(macos-15-intel)에서 실행됩니다.
# 결과물: Itda-v0.1.ipa (GitHub Release v0.1.0 자산으로 업로드)
#
set -euo pipefail

echo "================ Xcode ================"
xcodebuild -version || true
xcode-select -p || true
sw_vers || true

echo "================ XcodeGen ================"
if ! command -v xcodegen >/dev/null 2>&1; then
  export HOMEBREW_NO_AUTO_UPDATE=1
  export HOMEBREW_NO_INSTALL_CLEANUP=1
  export HOMEBREW_NO_ENV_HINTS=1
  brew install xcodegen
fi
xcodegen --version

echo "================ Generate project ================"
xcodegen generate
xcodebuild -list -project Itda.xcodeproj

trap 'echo "---- build.log tail ----"; tail -n 150 build.log 2>/dev/null || true' ERR

echo "================ Archive (unsigned) ================"
xcodebuild \
  -project Itda.xcodeproj \
  -scheme Itda \
  -configuration Release \
  -sdk iphoneos \
  -archivePath build/Itda.xcarchive \
  archive \
  CODE_SIGN_IDENTITY="" \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGN_ENTITLEMENTS="" \
  | tee build.log

echo "================ Package IPA ================"
APP_PATH="build/Itda.xcarchive/Products/Applications/Itda.app"
test -d "$APP_PATH"

rm -rf Payload Itda-v0.1.ipa
mkdir -p Payload
cp -R "$APP_PATH" Payload/Itda.app
zip -qry Itda-v0.1.ipa Payload

ls -lh Itda-v0.1.ipa
/usr/libexec/PlistBuddy -c "Print :CFBundleDisplayName" Payload/Itda.app/Info.plist || true
/usr/libexec/PlistBuddy -c "Print :CFBundleIdentifier" Payload/Itda.app/Info.plist || true
/usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" Payload/Itda.app/Info.plist || true

echo "================ Upload release asset ================"
if [ -z "${GH_TOKEN:-}" ]; then
  echo "GH_TOKEN 이 없어 릴리스 업로드를 건너뜁니다."
  exit 1
fi

gh release delete v0.1.0 --repo "${GITHUB_REPOSITORY}" --yes --cleanup-tag 2>/dev/null || true
gh release create v0.1.0 Itda-v0.1.ipa \
  --repo "${GITHUB_REPOSITORY}" \
  --title "Itda v0.1.0 (unsigned IPA)" \
  --notes "잇다(Itda) iOS 프로토타입 v0.1.0 서명 없는 IPA 빌드입니다. Sideloadly/AltStore 등으로 재서명해 설치하세요."

echo "완료: Itda-v0.1.ipa 업로드됨"
