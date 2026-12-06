# Brella UI direction

This is a design brief, not an implemented interface. UI work starts only after
the pinned upstream baseline builds and its performance is measured.

## Visual principles

- Minimal, quiet, compact browser chrome.
- Dark navy/charcoal surfaces with restrained blue accent; light theme later.
- Thin toolbar and compact tabs, with comfortable hit targets.
- Browser content receives the majority of the window.
- Keep icons simple and consistent; labels appear where they improve clarity.
- Avoid decorative gradients, excessive blur, large panels, and persistent widgets.
- Respect Windows title-bar behavior and accessibility settings.

## Reference interpretation

The user's supplied browser screenshot is a reference for density and atmosphere:
a slim top bar, a narrow vertical rail, small controls, and a large content area.
Helium is a style reference for restraint, not a source to copy pixel-for-pixel.
Brella must use its own logo, icons, assets, and exact layout.

## Interaction rules

- Keyboard navigation and shortcuts are first-class.
- Address/search field must be easy to focus and select.
- Active tab is visually distinct; close controls appear only where appropriate
  and should not clutter inactive tabs.
- Sidebar can be collapsed and should not reduce content width unnecessarily.
- Menus and popovers open quickly and close predictably.
- Motion is subtle, optional where possible, and never required to understand state.

## Performance guardrails

- No continuous animation when the browser is idle.
- No polling loops for UI state when events are available.
- Avoid loading large UI assets on startup.
- Avoid adding a separate background process solely for visual effects.
- Measure startup, idle memory, and tab responsiveness before and after UI changes.

## Initial screen hierarchy

1. Browser content.
2. Compact tab strip and address/search toolbar.
3. Optional sidebar.
4. Contextual controls only when needed.

The first UI prototype should implement only the toolbar, tabs, navigation, and
a minimal new-tab page. Download and AdBlock panels come after basic browser
navigation and performance have been validated.
