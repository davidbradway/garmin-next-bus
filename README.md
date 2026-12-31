# Durham Bus Times

[![Build](https://github.com/garmin-next-bus/garmin-next-bus/actions/workflows/build.yml/badge.svg?branch=main)](https://github.com/garmin-next-bus/garmin-next-bus/actions/workflows/build.yml)

Live GoDurham arrivals on a Garmin watch (Connect IQ).

Tested on a Forerunner 745 and an Instinct 2. The other supported Forerunner,
fēnix, epix and Instinct models still need testing on real watches. The source
includes targets for Instinct 2, 2S, 2X Solar, 3 AMOLED (45 mm and 50 mm,
including 50 mm Tactical), 3 Solar and Solar Tactical (45 mm and 50 mm),
monochrome Crossover and E (40 mm and 45 mm).
See [manifest.xml](manifest.xml) for the build targets.

Website: <https://garmin-next-bus.github.io/garmin-next-bus/>

<img src="docs/screenshot.png" width="240" alt="The app on a Forerunner 745, listing the next three route 1 buses at Club Blvd at Northgate Mall: 5 minutes (2 late), 32 minutes and 62 minutes">

- **UP / DOWN**: switch between saved stops
- **START / GPS**: add a stop by its number, or remove the current one
- **Hold UP** while entering a number: switch between four and six digits
- **BACK**: exit

Find a stop number with the
[stop search](https://garmin-next-bus.github.io/garmin-next-bus/#find).

Saved stops are stored only on the watch. The paired phone must be nearby,
because the watch loads data through it.

`sched` means the estimate equals the timetable, so there may be no live
tracking for that bus yet.

## Install

Use the build for your watch's target.

1. On a computer, download the file for your watch:
   - **Forerunner 745**: [DurhamBusTimes.prg](https://github.com/garmin-next-bus/garmin-next-bus/releases/latest/download/DurhamBusTimes.prg)
   - **Other watches** use `DurhamBusTimes-<model>.prg`, such as
     `DurhamBusTimes-fenix7.prg`. Check the
     [latest release](https://github.com/garmin-next-bus/garmin-next-bus/releases/latest)
     for the builds currently available. Both sizes of Instinct 3 Solar and
     Solar Tactical use the `instinct3solar45mm` target. The 50 mm Instinct 3
     AMOLED Tactical uses `instinct3amoled50mm`.
     See [manifest.xml](manifest.xml) for every target in the source.
2. Connect the watch with a USB data cable.
   - **Windows**: open the watch under **This PC**.
   - **Mac**: open the watch in Finder if it appears as a drive. For a watch
     that uses MTP, quit Garmin Express and use an MTP app such as
     [OpenMTP](https://openmtp.ganeshrvel.com/).
3. Copy the `.prg` file into the watch's `GARMIN/APPS` folder.
4. Unplug the watch, press START (GPS on Instinct) on the watch face and look for **Durham Bus Times**.

If the watch only charges, try another port or data cable. If the watch has a
USB Mode setting, choose MTP or Mass Storage for file transfer. The file may
disappear from `APPS` after installation.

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
[GitHub issue](https://github.com/garmin-next-bus/garmin-next-bus/issues), but it
may not get a reply. Arrival times can be wrong or missing, so don't rely on
them for a trip you can't miss.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) and the [to-do list](TODO.md).

## License

[MIT](LICENSE)
