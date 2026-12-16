#!/bin/bash
# Copia a interface web (a mesma do GitHub Pages) para dentro do app.
set -e
cd "$(dirname "$0")"
rm -rf www && mkdir -p www
cp ../index.html ../icon-192.png ../icon-512.png ../apple-touch-icon.png www/
cp node_modules/@capacitor/core/dist/capacitor.js www/capacitor.js   # expõe capacitorExports.registerPlugin no WebView
# no app nativo não há service worker nem manifesto
sed -i '' -e 's|<link rel="manifest" href="manifest.webmanifest">||' -e "s|if('serviceWorker' in navigator){try{navigator.serviceWorker.register('sw.js')}catch(e){}}||" www/index.html 2>/dev/null || \
sed -i -e 's|<link rel="manifest" href="manifest.webmanifest">||' -e "s|if('serviceWorker' in navigator){try{navigator.serviceWorker.register('sw.js')}catch(e){}}||" www/index.html
echo "www/ atualizado a partir de ../index.html"
# ícone do app (se o projeto iOS já existir)
ICONDIR=ios/App/App/Assets.xcassets/AppIcon.appiconset
[ -d "$ICONDIR" ] && cp resources/AppIcon-1024.png "$ICONDIR/AppIcon-1024.png"
true
