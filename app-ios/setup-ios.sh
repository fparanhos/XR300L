#!/bin/bash
# Roda UMA vez depois de "npx cap add ios": permissões de Bluetooth no Info.plist, ícone e nome de exibição.
set -e
cd "$(dirname "$0")"
PL=ios/App/App/Info.plist
PB=/usr/libexec/PlistBuddy
$PB -c "Add :NSBluetoothAlwaysUsageDescription string 'O app conversa com o módulo piggyback da moto pelo Bluetooth.'" $PL 2>/dev/null || $PB -c "Set :NSBluetoothAlwaysUsageDescription 'O app conversa com o módulo piggyback da moto pelo Bluetooth.'" $PL
$PB -c "Add :NSBluetoothPeripheralUsageDescription string 'O app conversa com o módulo piggyback da moto pelo Bluetooth.'" $PL 2>/dev/null || true
$PB -c "Add :CFBundleDisplayName string 'PB-XR300'" $PL 2>/dev/null || $PB -c "Set :CFBundleDisplayName 'PB-XR300'" $PL
$PB -c "Add :UIViewControllerBasedStatusBarAppearance bool false" $PL 2>/dev/null || true
$PB -c "Add :UIStatusBarStyle string UIStatusBarStyleLightContent" $PL 2>/dev/null || $PB -c "Set :UIStatusBarStyle UIStatusBarStyleLightContent" $PL
# ícone: um PNG 1024×1024 único (Xcode 14+ aceita "single size")
ICONDIR=ios/App/App/Assets.xcassets/AppIcon.appiconset
mkdir -p "$ICONDIR"
cp resources/AppIcon-1024.png "$ICONDIR/AppIcon-1024.png"
cat > "$ICONDIR/Contents.json" <<'JSON'
{ "images": [ { "filename": "AppIcon-1024.png", "idiom": "universal", "platform": "ios", "size": "1024x1024" } ],
  "info": { "author": "xcode", "version": 1 } }
JSON
echo "Info.plist e ícone configurados. Agora: npm run ios:sync && npm run ios:open"
