# Building Brella on Windows

## Important

Chromium is a very large native C++ project. A full build can take many hours,
download and unpack a large source tree, and require well over 100 GB of free
NTFS disk space. A fast SSD, many CPU cores, and substantial RAM are strongly
recommended. A build may fail or run slowly on a low-memory machine.

The initial script builds the pinned upstream ungoogled Chromium Windows
baseline. It does not yet apply Brella branding or custom UI patches.

## Upstream requirements

Follow the requirements for the pinned release in the official
[ungoogled Chromium Windows repository](https://github.com/ungoogled-software/ungoogled-chromium-windows).

At the time this repository was initialized, the upstream instructions specify:
- Windows 10 x64 or newer;
- Git;
- Python 3.11 or newer, with Windows long-path support enabled;
- 7-Zip;
- Visual Studio C++ build tools and Windows SDK required by that Chromium release;
- Python modules listed by upstream, including pinned httplib2 and clang versions;
- a Developer Command Prompt/PowerShell environment for Visual Studio.

Do not install Google's depot_tools for this upstream workflow. The
ungoogled Chromium Windows project uses its own build process.

## Prepare

1. Install Visual Studio with the C++ desktop workload and the components required
   by the current pinned Chromium release.
2. Install Python 3.11+ and enable long paths when prompted.
3. Install Git and 7-Zip.
4. Ensure the build drive is NTFS and has at least 150 GB free; more space is safer.
5. Open a Visual Studio Developer PowerShell/Command Prompt.
6. From the Brella repository root, run:

~~~powershell
.\scripts\Check-Environment.ps1
~~~

Resolve any reported blockers before starting the build.

## Build

~~~powershell
.\scripts\Build-Brella.ps1
~~~

The script:
1. clones upstream with submodules if the checkout does not exist;
2. fetches tags and checks out the pinned tag;
3. verifies the checkout is exactly on the expected tag;
4. runs upstream build.py;
5. runs upstream package.py;
6. leaves build output in the upstream build directory;\n7. writes build provenance to artifacts/upstream-build-info.json.

No script in this repository deletes the upstream build directory or user profiles.
If a build fails, read the upstream recovery instructions before removing any
generated files. Do not remove the download cache unless the upstream guide
specifically recommends it for the failure encountered.

## Reproducibility

Record the upstream tag, resolved commit SHA, Windows version, Visual Studio
version, Python version, build start/end time, and whether packaging succeeded.
Do not describe the resulting executable as a Brella-branded release until
branding and product-specific validation are implemented.
