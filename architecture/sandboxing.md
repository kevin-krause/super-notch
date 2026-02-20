---
tags:
  - architecture
  - security
---

# Sandboxing

Plugin security boundaries and permission model to ensure stability and protect users.

## Security Boundaries

- Plugins run in isolated contexts
- No direct access to filesystem outside designated plugin storage
- No network access without explicit permission
- No access to other plugins' data or state

## Permission Model

Plugins declare required permissions in their manifest:

```
permissions:
  - camera:read
  - clipboard:read-write
  - network:api.example.com
  - storage:local
```

Users approve permissions at install time and can revoke them later.

## Stability Guarantees

- A crashing plugin must not crash the host app
- Resource limits (memory, CPU) prevent runaway plugins
- Watchdog process monitors plugin health

## Open Questions

- App Store sandboxing compatibility? (If distributed via Mac App Store)
- Code signing requirements for plugins?
- How to audit third-party plugin code?
- Sandboxing model: macOS sandbox profiles vs custom isolation?
