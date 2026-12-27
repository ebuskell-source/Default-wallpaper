# 7.9.0: the Hub-closed check on a real Mac, and the sign-in script still runs.
mkdir -p out; D="/Library/Application Support/ca.schoolathome.welcomevideo"
sudo installer -pkg ci/test.pkg -target / > out/install.txt 2>&1; sleep 5
osascript -l JavaScript -e 'ObjC.import("Foundation"); var app=Application.currentApplication(); app.includeStandardAdditions=true; var p=app.doShellScript("/usr/bin/curl -sSL --max-time 10 https://hub.schoolathome.ca/"); /The Hub is currently closed/.test(p) ? "closed" : "open"' > out/hub.txt 2>&1
osascript -l JavaScript "$D/signin.js" status > out/status.txt 2>&1
grep -n "Version 7.9.0" "$D/release-notes.md" >> out/install.txt
cat out/hub.txt out/status.txt > out/summary.txt
