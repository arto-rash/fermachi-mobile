#!/usr/bin/env bash
# Store builds against production. Usage: tool/release.sh ios|android
#   ios      → build/ios/ipa/*.ipa   (upload with Transporter / App Store Connect)
#   android  → build/app/outputs/bundle/release/app-release.aab (Play Console)
# The version comes from pubspec.yaml (bump the +build number for every upload).
set -euo pipefail

cd "$(dirname "$0")/.."
target="${1:-}"
env_file="env/prod.json"

if [[ "$target" != "ios" && "$target" != "android" ]]; then
  echo "usage: tool/release.sh ios|android" >&2
  exit 2
fi

api=$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1])).get("API_BASE_URL",""))' "$env_file")
if [[ "$api" != https://* ]]; then
  echo "refusing: $env_file API_BASE_URL is '$api' (must be https)" >&2
  exit 1
fi
maptiler=$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1])).get("MAPTILER_KEY",""))' "$env_file")
if [[ -z "$maptiler" ]]; then
  echo "warning: MAPTILER_KEY is empty in $env_file; maps fall back to public OSM tiles" >&2
fi

flags=(--release "--dart-define-from-file=$env_file" --no-tree-shake-icons)
version=$(grep -E '^version:' pubspec.yaml | awk '{print $2}')
echo "Building $target $version against $api"

if [[ "$target" == "ios" ]]; then
  if grep -q YOUR_TEAM_ID ios/ExportOptions.plist; then
    echo "warning: ios/ExportOptions.plist still has YOUR_TEAM_ID; export will fail until it is set" >&2
  fi
  [[ -f ios/Runner/GoogleService-Info.plist ]] || echo "warning: no ios/Runner/GoogleService-Info.plist; push stays off" >&2
  flutter build ipa "${flags[@]}" --export-options-plist=ios/ExportOptions.plist
  echo "IPA: $(ls -1 build/ios/ipa/*.ipa 2>/dev/null || echo 'not exported (archive at build/ios/archive/Runner.xcarchive)')"
else
  [[ -f android/key.properties ]] || echo "warning: no android/key.properties; the bundle is signed with the DEBUG key and Play will reject it" >&2
  [[ -f android/app/google-services.json ]] || echo "warning: no android/app/google-services.json; push stays off" >&2
  flutter build appbundle "${flags[@]}"
  echo "AAB: build/app/outputs/bundle/release/app-release.aab"
fi
