# Initial architecture

## Source of truth

Brella uses the platform-specific
[ungoogled Chromium Windows repository](https://github.com/ungoogled-software/ungoogled-chromium-windows)
as its initial build entry point. The upstream Windows repository provides the
platform-specific scripts, dependency manifest, patches, and packaging workflow.
The common ungoogled Chromium repository alone is not a complete Windows build system.

## Bootstrap phase

At this stage, Brella does not yet maintain a Chromium source fork or a custom
browser interface. The repository stores:
- product scope and roadmap;
- a pinned upstream release identifier;
- local environment checks;
- a wrapper around the upstream documented build/package commands;
- future validation and benchmark plans.

The upstream checkout is placed in vendor/ungoogled-chromium-windows and is
ignored by Git. It is not copied into Brella's own source tree.

## Future UI direction

Chromium's desktop browser UI is largely implemented with native C++ Views and
browser-specific code, not as an Electron renderer. UI work must therefore be
planned against the exact Chromium revision and built with the upstream toolchain.
We will first map the browser shell components, then make small, testable changes.

## Performance principles

- Measure before and after each meaningful change.
- Prefer Chromium's existing efficient primitives over new background processes.
- Avoid unnecessary polling, timers, animations, and duplicate state.
- Keep tab suspension or memory-saving policies out of the initial baseline;
  evaluate them later with correctness tests.
- Preserve upstream security fixes and supported browser behavior.

## Data and profile safety

- Never modify or delete the user's existing Umbrella profile.
- Brella must use its own profile directory.
- Profile migrations must be explicit, validated, and reversible.
- Build scripts must not remove user data or run broad cleanup commands.
- Any future profile format change requires backup and rollback tests.

## Upstream pin

The initial baseline is pinned to the Windows release tag
158.0.8127.107-1.1. Updates must be reviewed deliberately:
check the upstream release notes, Chromium security status, patch compatibility,
and build requirements before changing the pin.
