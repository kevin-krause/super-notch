---
aliases:
  - SuperNotch
tags:
  - project
  - macos
  - ai
---
# SuperNotch

A macOS-native AI assistant platform that lives directly in the MacBook notch, transforming it into an interactive, extensible interface for productivity and contextual tools.

## Core Vision

Turn the MacBook notch into a persistent, intelligent interface layer -- enabling real-time assistance, contextual tools, and user-developed extensions. Think **Raycast meets the notch**, with a community-driven plugin ecosystem.

## Documentation

### Features
- [[ai-assistant]] -- Built-in AI notch assistant (Phase 1 primary feature)
- [[plugin-ecosystem]] -- Plugin infrastructure and community hub
- [[developer-platform]] -- SDK and plugin development interfaces

### Architecture
- [[plugin-runtime]] -- Runtime, loader, and plugin lifecycle
- [[native-bridges]] -- macOS API bridges (Accessibility, Camera, Audio, Windowing)
- [[sandboxing]] -- Plugin security boundaries and permission model

### Planning
- [[roadmap]] -- Phased delivery plan and validation strategy
- [[competitors]] -- Competitive landscape and inspiration

## Product Philosophy

- Start minimal and focused: ship the AI notch assistant first
- Build the extensibility foundation early
- Allow the community to define the product's expansion surface
- Treat the notch as a programmable UI layer, not just a visual element

## Platform Scope

- **Initial target:** macOS native app (Swift / AppKit / SwiftUI)
- **Future expansion:** iOS version using similar plugin and assistant architecture

## End State Vision

A programmable notch platform where:
- The built-in AI assistant serves as the base layer
- The community defines most functionality
- The notch becomes a persistent intelligent interaction surface
- The ecosystem evolves similarly to Raycast, but anchored in the notch UI itself
