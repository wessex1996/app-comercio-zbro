#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
team="$1"
[[ "$team" =~ ^[A-Z0-9]{10}$ ]] || { echo "Team ID inválido"; exit 1; }
export JAVA_HOME="$(/usr/libexec/java_home -v 17)"
out="$PWD/salida/$(date +%Y%m%d-%H%M%S)"
mkdir -p "$out"
cat > "$out/ExportOptions.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>method</key><string>debugging</string>
<key>teamID</key><string>$team</string>
<key>signingStyle</key><string>automatic</string>
</dict></plist>
EOF
xcodebuild -project iosApp/ComercioZbro.xcodeproj -scheme ComercioZbro -configuration Release -destination 'generic/platform=iOS' -archivePath "$out/ComercioZbro.xcarchive" -allowProvisioningUpdates DEVELOPMENT_TEAM="$team" archive
xcodebuild -exportArchive -archivePath "$out/ComercioZbro.xcarchive" -exportOptionsPlist "$out/ExportOptions.plist" -exportPath "$out/ipa" -allowProvisioningUpdates
ls "$out/ipa/"*.ipa
