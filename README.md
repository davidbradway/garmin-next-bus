# Next Bus

[![Build](https://github.com/davidbradway/garmin-next-bus/actions/workflows/build.yml/badge.svg?branch=main)](https://github.com/davidbradway/garmin-next-bus/actions/workflows/build.yml)

Live GoDurham arrivals on a Garmin Forerunner 745 (Connect IQ).

Website: <https://davidbradway.github.io/garmin-next-bus/>

<img src="docs/screenshot.png" width="240" alt="Next Bus on a Forerunner 745, listing the next three route 1 buses at Club Blvd at Northgate Mall: 5 minutes (2 late), 32 minutes and 62 minutes">

- **UP / DOWN**: switch between saved stops
- **START**: add a stop by its number, or remove the current one
- **Hold UP** while entering a number: switch between four and six digits
- **BACK**: exit

Find a stop number with the
[stop search](https://davidbradway.github.io/garmin-next-bus/#find).

Saved stops are stored only on the watch. The paired phone must be nearby,
because the watch loads data through it.

`sched` means the estimate equals the timetable, so there may be no live
tracking for that bus yet.

## Install

1. Download [NextBus.prg](https://github.com/davidbradway/garmin-next-bus/releases/latest/download/NextBus.prg)
   on a computer.
2. Connect the watch by USB. It shows up as a media device (MTP), not a USB drive.
   - **Windows**: no extra software. Open the watch under **This PC**.
   - **Mac**: install an MTP app such as [OpenMTP](https://openmtp.ganeshrvel.com/),
     and quit Garmin Express first.
3. Copy `NextBus.prg` into the watch's `GARMIN/APPS` folder.
4. Unplug the watch, press START on the watch face and look for **Next Bus**.

If the watch only charges, try another USB port, then check that its USB mode is
set to MTP in the system settings. The file may disappear from `APPS` once the
watch has installed it; that is normal.

## Build

    docker run --rm -v "$PWD:/app" -w /app --entrypoint /bin/bash \
      ghcr.io/matco/connectiq-tester:latest scripts/build.sh

Output goes to `out/`. Each build is signed with a throwaway key.

Arrival data: [GoDurham](https://godurhamtransit.org/developer-resources).
Unofficial; not affiliated with GoDurham or Garmin.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) and the [to-do list](TODO.md).

## License

[MIT](LICENSE)
