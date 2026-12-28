# To do

## Test

- [ ] Check `simulator.png` from the latest Actions run
- [ ] Install `NextBus.prg` on a real Forerunner 745
- [ ] On the watch: add, switch and remove stops, and compare arrivals with GoDurham's site
- [ ] Try the error cases: phone out of range, wrong stop number, no more buses today
- [ ] Decide what to do when the watch isn't set to Durham time (minutes are wrong today)

## Releases

- [x] Build and attach `NextBus.prg` to a GitHub release when a version tag is pushed
- [ ] Choose how to sign releases (each build now uses a throwaway key)
- [x] Keep the tag and the version in `manifest.xml` in step
- [ ] Publish the first release, v0.1.0, after testing on the watch

## Website (GitHub Pages)

- [ ] Make the repo public first: while it is private, visitors cannot download releases
- [x] Make a page with a download link for the latest release (`docs/index.html`)
- [ ] Turn on GitHub Pages: Settings > Pages > branch `main`, folder `/docs`
- [x] Include the install and use instructions from the README
- [ ] Add a screenshot
- [ ] Link the site from the README and the repo's website field

## Stop lookup

- [ ] Give people an easy way to find their four-digit stop number (search by name or map)
- [ ] Check whether GoDurham already has a page to link to before building one
- [ ] Link it from the README and the website

## Repo basics

- [x] Add a `LICENSE` (MIT)
- [x] Add a `.gitignore` for `out/` and signing keys
- [x] Add a build status badge to the README
- [ ] Add a screenshot to the README
- [x] Add a `CHANGELOG.md`
- [x] Add a short `CONTRIBUTING.md` and an issue template
- [ ] Add repo topics
