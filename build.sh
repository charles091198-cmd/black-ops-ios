#!/usr/bin/env bash
set -euo pipefail

kit_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source_dir="$kit_dir/dolphin-source"
upstream_revision=b32607aabe95ffa53815f1d227e25a28e9824ba2

if [[ "$(uname -s)" != Darwin ]]; then
  echo "Build requires macOS with Xcode. Use the included GitHub Actions workflow from Windows."
  exit 1
fi

if [[ ! -d "$source_dir/.git" ]]; then
  git init "$source_dir"
  git -C "$source_dir" remote add origin https://github.com/CelloSerenity/dolphin-ios.git
  git -C "$source_dir" fetch --depth 1 origin "$upstream_revision"
  git -C "$source_dir" checkout --detach FETCH_HEAD
fi

if [[ "$(git -C "$source_dir" rev-parse HEAD)" != "$upstream_revision" ]]; then
  echo "dolphin-source is at a different revision. Move that directory aside before building."
  exit 1
fi

if ! git -C "$source_dir" apply --reverse --check "$kit_dir/black-ops.patch" 2>/dev/null; then
  git -C "$source_dir" apply "$kit_dir/black-ops.patch"
fi
project_file="$source_dir/Source/iOS/App/DolphiniOS.xcodeproj/project.pbxproj"
# Xcode 27.1 requires iOS 15 or later. Preserve higher target minimums.
perl -pi -e 's/(IPHONEOS_DEPLOYMENT_TARGET = )14\.0;/${1}15.0;/g' "$project_file"

icon_path="$source_dir/Source/iOS/App/DolphiniOS/Assets.xcassets/AppIconBeta.appiconset/diosyellowbeta.png"
cp "$kit_dir/Black-Ops-Icon.png" "$icon_path"

git -C "$source_dir" submodule update --init --recursive

build_dir="$(mktemp -d)"
trap 'rm -rf "$build_dir"' EXIT
cd "$source_dir"
xcodebuild archive \
  -project Source/iOS/App/DolphiniOS.xcodeproj \
  -scheme 'DiOS (NJB)' \
  -configuration 'Release (Beta, Non-Jailbroken)' \
  -destination 'generic/platform=iOS' \
  -sdk iphoneos \
  -archivePath "$build_dir/BlackOps.xcarchive" \
  -derivedDataPath "$build_dir/DerivedData" \
  DOL_PBID_ORGANIZATION_IDENTIFIER="${BLACK_OPS_BUNDLE_PREFIX:-org.wiilauncher.blackops}" \
  DOL_BUILD_SOURCE=development \
  ASSETCATALOG_COMPILER_APPICON_NAME=AppIconBeta \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO

app="$build_dir/BlackOps.xcarchive/Products/Applications/DolphiniOS.app"
find "$app/PlugIns" -name '*.appex' -print -quit | grep -q .
mkdir -p "$build_dir/Payload"
cp -R "$app" "$build_dir/Payload/"
(cd "$build_dir" && zip -qr Black-Ops.ipa Payload)
mv "$build_dir/Black-Ops.ipa" "$kit_dir/"
