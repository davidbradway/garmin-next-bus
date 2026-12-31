#!/bin/bash
# Runs inside ghcr.io/matco/connectiq-tester (Garmin's SDK, packaged by a third
# party). Builds the app, checks that it compiles for every watch in the manifest,
# runs the tests and takes simulator screenshots for representative screen layouts.
D=fr745
mkdir -p out
# Throwaway signing key, so no key is ever stored in the repo.
openssl genrsa -out /tmp/key.pem 4096 2>/dev/null
openssl pkcs8 -topk8 -inform PEM -outform DER -in /tmp/key.pem -out /tmp/key.der -nocrypt
set -e
monkeyc -f monkey.jungle -d $D -o out/DurhamBusTimes.prg -y /tmp/key.der -r -w -l 1
monkeyc -f monkey.jungle -d $D -o /tmp/test.prg -y /tmp/key.der -t -l 1
monkeyc -e -f monkey.jungle -o /tmp/all.iq -y /tmp/key.der -r -w -l 1 2>&1 | tee /tmp/iq.log
test "${PIPESTATUS[0]}" = 0
# A watch that wants another icon size: add it to scripts/launcher_icons.py.
if grep "launcher icon" /tmp/iq.log; then exit 1; fi
SCREENS=(
  fr255s fr745 fr255 fenix7x fr265s fr265 fr965
  instinct2s instinct3amoled45mm instinct3amoled50mm instinct3solar45mm instincte40mm instinctcrossover
)
for s in "${SCREENS[@]}"; do
  monkeyc -f demo.jungle -d "$s" -o "/tmp/demo-$s.prg" -y /tmp/key.der -l 1
done
set +e
(apt-get update && apt-get install -y imagemagick) >/dev/null 2>&1
export DISPLAY=:1
Xvfb :1 -screen 0 1280x1024x24 & sleep 2
simulator >/tmp/sim.log 2>&1 & sleep 8
timeout 90 monkeydo /tmp/test.prg $D -t | tee /tmp/result.txt
for s in "${SCREENS[@]}"; do
  timeout 25 monkeydo "/tmp/demo-$s.prg" "$s" & sleep 20
  import -window root "out/simulator-$s.png"
  wait $!
done
grep -q "^PASSED" /tmp/result.txt
