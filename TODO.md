# To do

## Test

- [x] Check `simulator.png` from the latest Actions run
- [x] Install `DurhamBusTimes.prg` on a real Forerunner 745
- [ ] Have at least one other person test it, and record their watch model
- [x] On the watch: add, switch and remove stops, and compare arrivals with GoDurham's site
- [x] On the watch: hold UP while adding a stop, then add a six-digit stop
- [ ] Try the error cases: phone out of range, wrong stop number, no more buses today
- [x] Show the right minutes when the watch isn't set to Durham time

## Releases

- [x] Build and attach `DurhamBusTimes.prg` to a GitHub release when a version tag is pushed
- [x] Sign releases with one permanent key (`GARMIN_SIGNING_KEY` secret)
- [x] Keep the tag and the version in `manifest.xml` in step
- [x] Publish the first release, v0.1.0
- [x] Release workflow: export a signed `.iq` for the Connect IQ store
- [x] Release workflow: build a `.prg` for each watch in the manifest
- [x] Back up the signing key outside GitHub
- [ ] Release 1.0.0 and submit it to the Connect IQ store

## Website (GitHub Pages)

- [x] Make the repo public, so visitors can download releases
- [x] Make a page with a download link for the latest release (`docs/index.html`)
- [x] Turn on GitHub Pages: <https://garmin-next-bus.github.io/garmin-next-bus/>
- [x] Include the install and use instructions from the README
- [x] Add a screenshot
- [x] Link the site from the repo's website field
- [x] Link the site from the README

## Stop lookup

- [x] Give people an easy way to find their stop number (search by name)
- [x] Link it from the README and the website

## Repo basics

- [x] Add a `LICENSE` (MIT)
- [x] Add a `.gitignore` for `out/` and signing keys
- [x] Add a build status badge to the README
- [x] Add a screenshot to the README
- [x] Add a `CHANGELOG.md`
- [x] Add a short `CONTRIBUTING.md` and an issue template
- [x] Add repo topics
