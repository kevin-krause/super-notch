---
tags:
  - architecture
---

# Native Bridges

Abstraction layer that provides plugins with safe access to macOS system APIs.

## Bridged APIs

| API Domain | macOS Framework | Use Cases |
|---|---|---|
| Accessibility | Accessibility API | Screen reading, UI automation |
| Camera | AVFoundation | Webcam preview, face detection |
| Audio | CoreAudio / AVAudioEngine | Audio capture, playback, processing |
| Windowing | AppKit / WindowServer | Window management, positioning |
| Notifications | UserNotifications | System-level alerts |
| Clipboard | NSPasteboard | Clipboard access and monitoring |
| Calendar | EventKit | Calendar events and reminders |

## Design Principles

- Plugins never access raw system APIs directly
- All access goes through the bridge abstraction
- Bridges enforce permission checks before granting access
- Each bridge is opt-in per plugin (declared in plugin manifest)

## Open Questions

- Which bridges are essential for Phase 1 vs can wait?
- How granular should permissions be? (e.g., "camera" vs "camera:read-only")
- How to handle API differences across macOS versions?
