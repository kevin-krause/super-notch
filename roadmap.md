---
tags:
  - planning
---

# Roadmap

## Phase 1 -- AI Notch Assistant (Initial Release)

Ship the built-in [[ai-assistant]] as the core product. This is the only first-party functional module at launch.

**Deliverables:**
- macOS native app with notch integration
- AI assistant with meeting and workflow support
- Basic notch UI framework

## Phase 2 -- Plugin Ecosystem Foundation

Establish the [[plugin-ecosystem]] infrastructure.

**Deliverables:**
- [[plugin-runtime]] and loader
- Plugin interface and [[developer-platform|SDK]]
- [[native-bridges]] for core macOS APIs
- Community tab for browsing and installing plugins

## Phase 3 -- Developer Platform and SDK

Open the platform to external developers.

**Deliverables:**
- Public SDK and documentation
- Plugin scaffolding tooling
- Developer portal
- [[sandboxing]] and security model finalized

## Future -- iOS Expansion

Port the assistant and plugin architecture to iOS, leveraging Dynamic Island.

## Early Validation Strategy

1. Kevin acts as the first plugin developer, using the exposed interfaces to validate:
   - Plugin creation workflow
   - Installation flow
   - Runtime integration
   - Developer experience
2. A secondary user installs and uses the plugin alongside the built-in assistant to validate ecosystem viability
