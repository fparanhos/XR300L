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

# iOS 26+: o SDK exige o ciclo de vida por cenas (UIScene); o modelo do Capacitor não traz. Sem isto o app abre preto e trava.
python3 - <<'PY'
import plistlib
p='ios/App/App/Info.plist'; d=plistlib.load(open(p,'rb'))
d['UIApplicationSceneManifest']={'UIApplicationSupportsMultipleScenes':False,'UISceneConfigurations':{'UIWindowSceneSessionRoleApplication':[{'UISceneConfigurationName':'Default Configuration','UISceneStoryboardFile':'Main','UISceneDelegateClassName':'$(PRODUCT_MODULE_NAME).SceneDelegate'}]}}
d['UIRequiredDeviceCapabilities']=['arm64']
plistlib.dump(d,open(p,'wb'))
PY
grep -q "class SceneDelegate" ios/App/App/AppDelegate.swift || cat >> ios/App/App/AppDelegate.swift <<'SWIFT'

// iOS 26: o SDK exige o ciclo de vida por cenas (UIScene). O storyboard Main é carregado na janela da cena.
class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
        guard let url = URLContexts.first?.url else { return }
        _ = ApplicationDelegateProxy.shared.application(UIApplication.shared, open: url, options: [:])
    }
}
SWIFT
# iOS mínimo 15 (o Xcode 26 recusa 14.0)
sed -i '' -e "s/platform :ios, '14.0'/platform :ios, '15.0'/" ios/App/Podfile 2>/dev/null || sed -i -e "s/platform :ios, '14.0'/platform :ios, '15.0'/" ios/App/Podfile
sed -i '' -e 's/IPHONEOS_DEPLOYMENT_TARGET = 14.0/IPHONEOS_DEPLOYMENT_TARGET = 15.0/g' ios/App/App.xcodeproj/project.pbxproj 2>/dev/null || sed -i -e 's/IPHONEOS_DEPLOYMENT_TARGET = 14.0/IPHONEOS_DEPLOYMENT_TARGET = 15.0/g' ios/App/App.xcodeproj/project.pbxproj
grep -q "IPHONEOS_DEPLOYMENT_TARGET'] = '15.0'" ios/App/Podfile || perl -0pi -e "s/post_install do \|installer\|\n  assertDeploymentTarget\(installer\)\nend/post_install do |installer|\n  assertDeploymentTarget(installer)\n  installer.pods_project.targets.each do |t|\n    t.build_configurations.each { |c| c.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '15.0' }\n  end\nend/" ios/App/Podfile

echo "Info.plist e ícone configurados. Agora: npm run ios:sync && npm run ios:open"
