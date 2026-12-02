#!/bin/zsh
# TLA BootPaper for Mac 7.7.0: the 7.6.0 package with the 5 changed files, rebuilt with Apple's pkgbuild/productbuild.
set -euo pipefail
here="${0:A:h}"; cd "$here"
rm -rf work out; mkdir -p work out
echo "Downloading 7.6.0..."
curl -fsSL -o work/old.pkg "https://raw.githubusercontent.com/ebuskell-source/Default-wallpaper/main/TLA-BootPaper/mac/TLA-BootPaper-7.6.0.pkg"
[[ "$(shasum -a 256 work/old.pkg | cut -d' ' -f1)" == 2f6492d78d6925e03cf550e788105bc7dbf73f3711ae347b58dae83289cada15 ]] || { echo "7.6.0 download doesn't match"; exit 1; }
pkgutil --expand-full work/old.pkg work/x
root="work/x/welcomevideo.pkg/Payload"
app="$root/Library/Application Support/ca.schoolathome.welcomevideo"
for f in common.zsh signin.js settings.zsh settings-app.js release-notes.md; do
  [[ -f "$app/$f" ]] || { echo "missing $f in 7.6.0"; exit 1; }
  cat "$f" > "$app/$f"          # (keeps the 7.6.0 file's permissions)
done
grep -q 'WV_RELEASE="7.7.0"' "$app/common.zsh"
pkgbuild --analyze --root "$root" work/component.plist >/dev/null
n=$(/usr/libexec/PlistBuddy -c 'Print' work/component.plist | grep -c 'RootRelativeBundlePath' || true)
for (( i = 0; i < n; i++ )); do
  for k in BundleIsRelocatable BundleIsVersionChecked; do
    /usr/libexec/PlistBuddy -c "Delete :$i:$k" work/component.plist >/dev/null 2>&1 || true
    /usr/libexec/PlistBuddy -c "Add :$i:$k bool false" work/component.plist
  done
done
pkgbuild --quiet --root "$root" --component-plist work/component.plist --scripts work/x/welcomevideo.pkg/Scripts \
  --identifier ca.schoolathome.welcomevideo.pkg --version 7.7.0 --install-location / --ownership recommended work/welcomevideo.pkg
sed 's/7\.6\.0/7.7.0/g' work/x/Distribution > work/Distribution
productbuild --quiet --distribution work/Distribution --package-path work out/TLA-BootPaper-7.7.0.pkg
(pkgutil --payload-files work/welcomevideo.pkg 2>/dev/null | wc -l | xargs echo "files in package:") || true
echo "sha256 $(shasum -a 256 out/TLA-BootPaper-7.7.0.pkg | cut -d' ' -f1) size $(stat -f%z out/TLA-BootPaper-7.7.0.pkg)" | tee out/info.txt
echo "DONE"
