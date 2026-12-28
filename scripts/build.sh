#!/bin/bash
# Runs inside ghcr.io/matco/connectiq-tester (Garmin's SDK, packaged by a third
# party). Builds the app, runs the tests, takes a simulator screenshot.
D=fr745
mkdir -p out
# Throwaway signing key, so no key is ever stored in the repo.
openssl genrsa -out /tmp/key.pem 4096 2>/dev/null
openssl pkcs8 -topk8 -inform PEM -outform DER -in /tmp/key.pem -out /tmp/key.der -nocrypt
set -e
monkeyc -f monkey.jungle -d $D -o out/NextBus.prg -y /tmp/key.der -r -w -l 1
monkeyc -f monkey.jungle -d $D -o /tmp/test.prg -y /tmp/key.der -t -l 1
monkeyc -f demo.jungle -d $D -o /tmp/demo.prg -y /tmp/key.der -l 1
set +e
(apt-get update && apt-get install -y imagemagick) >/dev/null 2>&1
export DISPLAY=:1
Xvfb :1 -screen 0 1280x1024x24 & sleep 2
simulator >/tmp/sim.log 2>&1 & sleep 8
timeout 90 monkeydo /tmp/test.prg $D -t | tee /tmp/result.txt
timeout 60 monkeydo /tmp/demo.prg $D & sleep 25
import -window root out/simulator.png
grep -q "^PASSED" /tmp/result.txt
