---
tags:
  - feature
  - platform
  - developer
---

# Developer Platform

Structured interfaces that allow plugin developers to build on SuperNotch.

## What Developers Can Do

- Access notch UI rendering surfaces
- Hook into system events and inputs
- Use official macOS native APIs via provided abstractions
- Extend notch behavior safely and modularly

## SDK Surface

The SDK should expose:
- **UI APIs** -- Render content in the notch area, handle interactions
- **System APIs** -- Abstracted access to macOS capabilities (see [[native-bridges]])
- **Event APIs** -- Subscribe to system events, user actions, lifecycle hooks
- **Storage APIs** -- Persist plugin-specific data locally

## Plugin Boundaries

Plugins run within controlled boundaries to ensure stability and security (see [[sandboxing]]).

## Open Questions

- What language(s) for plugins? (Swift only? Also support JS/TS via bridge?)
- Plugin templating / scaffolding tooling?
- Documentation and developer portal strategy?
- How to handle breaking SDK changes across versions?
