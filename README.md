# Brella Browser

**Brella Browser** is a new, independent Windows browser project built on
[ungoogled Chromium](https://github.com/ungoogled-software/ungoogled-chromium-windows).

Brella is intentionally separate from [Umbrella Browser](https://github.com/perosss03-spec/umbrella-browser).
Umbrella will remain untouched and available to its community; Brella will have
its own repository, roadmap, code, builds, and releases.

## Product priorities

1. **Performance and responsiveness** — measure before optimizing.
2. **Stability and data safety** — predictable profiles, safe upgrades, and recovery.
3. **Essential browser functionality** — navigation, tabs, bookmarks, history, downloads.
4. **Minimal original UI** — compact and clean, inspired by the usability principles of
   Helium, but designed as Brella.
5. **Optional features** — add only when their resource and maintenance costs are understood.

## Explicit non-goals for the initial project

- No VPN.
- No account or cloud sync.
- No heavy animations or unnecessary background services.
- No changes to Umbrella.

## Current status

**Milestone 0 / bootstrap.** The repository currently contains project documentation
and scripts to prepare and build a pinned upstream ungoogled Chromium Windows
release. This is not yet a Brella-branded browser build and does not include a
custom browser UI.

Upstream baseline: `158.0.8127.107-1.1` (ungoogled Chromium Windows release,
pinned for reproducibility; update deliberately after reviewing a newer release).

## Build on Windows

Read [docs/BUILDING.md](docs/BUILDING.md) before running any build scripts.
Chromium builds are very large and require Visual Studio C++ tools, Python,
Git, 7-Zip, long-path support, and substantial free disk space.

Run PowerShell from a Visual Studio Developer environment:

```powershell
.scriptsCheck-Environment.ps1
.scriptsBuild-Brella.ps1
```

The build script clones the upstream repository into `vendor/ungoogled-chromium-windows`,
checks out the pinned tag, and runs its documented build and packaging commands.
It does not alter Umbrella or delete existing user data.

## Roadmap

See [docs/ROADMAP.md](docs/ROADMAP.md) and [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Licensing

Chromium and ungoogled Chromium include components under multiple licenses.
Brella must preserve upstream license notices and provide corresponding source
and license information for any distributed build. See
[docs/LICENSING.md](docs/LICENSING.md).
