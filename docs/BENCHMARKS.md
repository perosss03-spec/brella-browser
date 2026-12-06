# Brella performance baseline

The first performance objective is measurement, not an unverified claim that
Brella is faster than another browser.

## Record environment

For every run record:
- PC CPU, RAM, storage type, and Windows build;
- browser name, exact version, and Chromium revision;
- clean or existing profile;
- extensions enabled;
- power mode and whether the machine is idle;
- test date and repetitions.

## Workloads

1. Cold start: launch from fully closed state; measure time until window and
   address bar are responsive.
2. Warm start: close and relaunch with the same profile.
3. Idle: wait 2 minutes after startup; record total browser process memory and CPU.
4. Tabs: open a fixed set of 10, 25, and 50 URLs; wait for load and idle; record
   memory, CPU, and responsiveness.
5. Media: play the same YouTube video at the same resolution for 5 minutes;
   note startup, dropped frames if available, CPU, and memory.
6. Session restore: close with a known set of tabs and restore; verify correctness.
7. Stability: leave the workload running for 30 minutes and record crashes,
   runaway CPU, and memory growth.

Use at least three runs where practical and report median values. Keep the page
set and test steps fixed across comparisons. Do not compare unrelated profiles,
versions, or machine states.

## Acceptance

- No browser crash in the test set.
- No lost bookmarks/history/session data.
- No persistent high CPU while idle without a documented cause.
- No regression in media playback or basic navigation.
- Performance improvements must be repeatable and accompanied by test conditions.
