# Brella Browser roadmap

## Milestone 0 — Repository and build baseline
- [x] Create a dedicated public repository, independent from Umbrella.
- [x] Record product scope and initial upstream version.
- [ ] Validate the Windows build environment.
- [ ] Build and launch the pinned upstream baseline.
- [ ] Record build provenance and baseline performance measurements.

Exit criteria: a reproducible Windows build launches, navigates, and keeps a profile across restarts. No Brella UI work until this baseline is reliable.

## Milestone 1 — Brella Core
- Establish product identity and executable/app metadata.
- Confirm profile location, user-data migration policy, and safe upgrade behavior.
- Keep the browser close to upstream until basic browser flows are tested.
- Add a repeatable smoke-test checklist.

## Milestone 2 — Performance and stability
Measure cold/warm startup, idle memory, 10/25/50-tab workloads, CPU under load,
YouTube playback, session restore, and responsiveness. Use identical pages, profile
conditions, hardware, and Chromium version when comparing browsers.

Do not claim performance superiority without recorded, repeatable measurements.
Do not trade security updates or correctness for a benchmark score.

## Milestone 3 — Minimal Brella UI
- Compact toolbar and tab strip.
- Address/search field with DuckDuckGo as the default search provider.
- Minimal menus and a compact optional sidebar.
- Clean new-tab page and user-selected background.
- Light/dark themes and accessible focus/keyboard behavior.

The design should be original Brella work, informed by the user's minimal reference
and Helium's restraint. Avoid copying proprietary assets or exact layouts.

## Milestone 4 — Essential browser features
- Bookmarks and history.
- Download manager.
- Extension support.
- Site permissions and privacy controls.
- Ad blocking, implemented only after the baseline and UI are stable.
- Browser-data import with validation and clear error handling.

No VPN is planned.

## Milestone 5 — Release readiness
- Chromium security update process.
- Regression and smoke tests.
- License/source notices and third-party inventory.
- Windows installer and portable package evaluation.
- Upgrade, uninstall, profile backup, and recovery tests.
- Public documentation and community contribution process.

## Change policy
Each milestone is developed on a separate branch and reviewed through a pull request.
Large related changes may be grouped, but a PR must remain testable and have clear
acceptance criteria. Umbrella is out of scope and must not be modified.
