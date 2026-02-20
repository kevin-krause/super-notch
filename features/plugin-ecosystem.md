---
tags:
  - feature
  - platform
---

# Plugin Ecosystem

Plugin infrastructure and community hub that enables users and developers to extend notch functionality.

## Plugin Capabilities

Examples of what plugins can do:
- Note-taking directly from the notch
- Webcam preview / mirror view
- Media controls
- Custom AI workflows
- System utilities using macOS native APIs
- Any custom feature built on top of exposed interfaces

## Platform Responsibilities

The core app provides:
- A plugin runtime and loader (see [[plugin-runtime]])
- A defined plugin interface and SDK (see [[developer-platform]])
- Native bridges to macOS APIs (see [[native-bridges]])
- A **community tab** where users can browse, install, and share plugins

## Community-Driven Model

The platform itself will not develop most plugins. The ecosystem is community-driven:
- Core team ships the AI assistant and platform infrastructure
- Community builds everything else
- Discovery and distribution happen through the built-in community tab

## Open Questions

- Plugin review/approval process? (Open marketplace vs curated?)
- Monetization model for plugin developers?
- How to handle plugin updates and versioning?
