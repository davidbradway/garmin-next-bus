# Next Bus

Live GoDurham arrivals on a Garmin Forerunner 745 (Connect IQ).

- **UP / DOWN**: switch between saved stops
- **START**: add a stop by its four-digit number, or remove the current one
- **BACK**: exit

Saved stops are stored only on the watch. The paired phone must be nearby,
because the watch loads data through it.

`sched` means the estimate equals the timetable, so there may be no live
tracking for that bus yet.

## Install

Connect the watch to a computer by USB and copy `NextBus.prg` into its
`GARMIN/APPS` folder. On a Mac you may need an MTP file-transfer app.

## Build

    docker run --rm -v "$PWD:/app" -w /app --entrypoint /bin/bash \
      ghcr.io/matco/connectiq-tester:latest scripts/build.sh

Output goes to `out/`. Each build is signed with a throwaway key.

Arrival data: [GoDurham](https://godurhamtransit.org/developer-resources).
Unofficial; not affiliated with GoDurham or Garmin.
