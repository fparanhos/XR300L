# PB‑XR300 — app para iPhone (Capacitor)

A interface é a mesma página do GitHub Pages (`../index.html`). Este diretório só a empacota
num app iOS e troca o Bluetooth Web pelo Bluetooth nativo (plugin `@capacitor-community/bluetooth-le`).
A página detecta sozinha onde está rodando: no navegador usa Web Bluetooth, no app usa o plugin.

## O que precisa no Mac
- Xcode 16 ou mais novo (App Store), aberto uma vez para aceitar a licença e instalar os componentes de iOS.
- Node.js 20+ (`brew install node` ou nodejs.org).
- CocoaPods: `sudo gem install cocoapods` (ou `brew install cocoapods`).
- Conta Apple Developer (já tem) logada no Xcode: Xcode → Settings → Accounts → Add.

## Primeira vez (uns 15 min)
```bash
cd app-ios
npm install                 # Capacitor + plugin Bluetooth
npm run www                 # copia ../index.html para www/
npx cap add ios             # cria a pasta ios/ (projeto Xcode)
bash setup-ios.sh           # permissões, UIScene (iOS 26), iOS 15, ícone
npx cap sync ios            # instala o plugin no projeto (CocoaPods)
npx cap open ios            # abre no Xcode (abre o App.xcworkspace)
```
No Xcode:
1. Selecione o alvo **App** → aba **Signing & Capabilities** → marque *Automatically manage signing* e escolha o seu **Team**. O Bundle ID é `com.fparanhos.pbxr300` (mude em `capacitor.config.json` se quiser outro, antes do `cap add ios`).
2. Conecte o iPhone pelo cabo (ou pelo Wi‑Fi, depois de parear uma vez), escolha ele no seletor de dispositivo no alto e aperte **▶ Run**.
3. Na primeira vez o iPhone pede para confiar no desenvolvedor: Ajustes → Geral → VPN e Gerenciamento de Dispositivo → seu Apple ID → Confiar.

O app abre, toca em **Conectar**, aparece a lista nativa com o **PB‑XR300**, e o resto é igual à versão web.

## Atualizar o app quando a página mudar
```bash
cd app-ios
npm run ios:sync            # copia a index.html nova e sincroniza
npm run ios:open            # Xcode → Run (ou Archive, abaixo)
```

## Distribuir pelo TestFlight (para você e amigos, sem App Store)
1. Em App Store Connect (appstoreconnect.apple.com) → Apps → **+** → New App: plataforma iOS, nome "PB‑XR300", Bundle ID o mesmo do projeto, SKU qualquer.
2. No Xcode: dispositivo **Any iOS Device (arm64)** → menu **Product → Archive**.
3. Na janela Organizer: **Distribute App → App Store Connect → Upload** (deixa tudo no padrão).
4. Em App Store Connect → TestFlight: o build aparece em uns minutos; adicione os testadores (e‑mail) ou crie um link público. Cada build vale 90 dias; suba outro quando quiser.
5. Testadores instalam o app **TestFlight** da App Store e aceitam o convite.

Para a App Store de verdade é o mesmo Archive, mais a ficha do app (capturas de tela, descrição, política de privacidade) e a revisão da Apple.

## Problemas comuns
- Erro "iOS deployment target 14.0, but the range of supported deployment target versions is 15.0…" → no `ios/App/Podfile` troque `platform :ios, '14.0'` por `'15.0'` e, no `post_install`, acrescente um laço que ponha `IPHONEOS_DEPLOYMENT_TARGET = '15.0'` em todos os pods; depois `npx cap sync ios`. No App.xcodeproj, Build Settings → iOS Deployment Target → 15.0.
- "No Account for Team …" → Xcode → Settings → Accounts → + → Apple ID da conta de desenvolvedor; depois Signing & Capabilities → Team.
- "Developer Mode disabled" → no iPhone: Ajustes → Privacidade e Segurança → Modo Desenvolvedor → ativar (reinicia).
- Abra sempre o **App.xcworkspace** (não o App.xcodeproj): só o workspace enxerga os Pods.
- App abre **preto** e o Xcode pausa em EXC_BREAKPOINT no AppDelegate com "UIScene life cycle is required for apps built with this SDK" → é o iOS 26; `setup-ios.sh` já adiciona o SceneDelegate e o `UIApplicationSceneManifest` no Info.plist (feito em 15/12).
- `pod install` falha → `sudo gem install cocoapods` e repita `npx cap sync ios`; em Mac Apple Silicon às vezes é `arch -x86_64 pod install` dentro de `ios/App`.
- "Signing for App requires a development team" → passo 1 do Xcode.
- Lista de Bluetooth vazia → o módulo precisa estar ligado e sem outra conexão ativa (desconecte o Bluefy/Chrome antes).
- Mudou algo em `capacitor.config.json` → `npx cap sync ios`.
