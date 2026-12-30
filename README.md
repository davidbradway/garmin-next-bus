# Durham Bus Times

[![Build](https://github.com/davidbradway/garmin-next-bus/actions/workflows/build.yml/badge.svg?branch=main)](https://github.com/davidbradway/garmin-next-bus/actions/workflows/build.yml)

Live GoDurham arrivals on a Garmin watch (Connect IQ).

Tried on a real Forerunner 745. Builds for other five-button Forerunner, fēnix and
epix models (listed in [manifest.xml](manifest.xml)) need testers.

Website: <https://davidbradway.github.io/garmin-next-bus/>

<img src="docs/screenshot.png" width="240" alt="The app on a Forerunner 745, listing the next three route 1 buses at Club Blvd at Northgate Mall: 5 minutes (2 late), 32 minutes and 62 minutes">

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

Each watch model needs its own file.

1. On a computer, download the file for your watch:
   - **Forerunner 745**: [DurhamBusTimes.prg](https://github.com/davidbradway/garmin-next-bus/releases/latest/download/DurhamBusTimes.prg)
   - **Other watches** in [manifest.xml](manifest.xml): `DurhamBusTimes-<model>.prg`
     from the [latest release](https://github.com/davidbradway/garmin-next-bus/releases/latest), such as `DurhamBusTimes-fenix7.prg`.
     These are not yet tried on real watches.
2. Connect the watch by USB. It shows up as a media device (MTP), not a USB drive.
   - **Windows**: no extra software. Open the watch under **This PC**.
   - **Mac**: install an MTP app such as [OpenMTP](https://openmtp.ganeshrvel.com/),
     and quit Garmin Express first.
3. Copy the `.prg` file into the watch's `GARMIN/APPS` folder.
4. Unplug the watch, press START on the watch face and look for **Durham Bus Times**.

If the watch only charges, try another USB port, then check that its USB mode is
set to MTP in the system settings. The file may disappear from `APPS` once the
watch has installed it; that is normal.

## Build

    docker run --rm -v "$PWD:/app" -w /app --entrypoint /bin/bash \
      ghcr.io/matco/connectiq-tester:latest scripts/build.sh

Output goes to `out/`. Each build is signed with a throwaway key.

Arrival data: [GoDurham](https://godurhamtransit.org/developer-resources/),
licensed under [CC BY 3.0](https://creativecommons.org/licenses/by/3.0/). The app
selects and reformats it.
Unofficial; not affiliated with or endorsed by GoDurham or Garmin.

## Privacy

The app has no accounts, ads or tracking, and its developer receives no data
from it. Your saved stops stay on the watch. To load arrivals, it sends the stop
number through your phone to GoDurham's arrivals service, which, like any web
service, can see the request and the internet address it came from. The website's
stop search loads the stop list from GoDurham in the same way, and the search
itself runs in your browser. The site is hosted by GitHub Pages. Garmin, GitHub
and GoDurham have their own privacy policies.

## No support, no warranty

This is a free hobby project, provided as is. There is no promise of support,
fixes, updates or continued availability. You can report a problem as a
[GitHub issue](https://github.com/davidbradway/garmin-next-bus/issues), but it
may not get a reply. Arrival times can be wrong or missing, so don't rely on
them for a trip you can't miss.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) and the [to-do list](TODO.md).

## License

[MIT](LICENSE)
