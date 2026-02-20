---
tags:
  - feature
  - phase-1
---

# AI Notch Assistant

The first-party AI agent integrated directly into the notch. This is the **Phase 1 primary feature** and the core value proposition of SuperNotch.

## What It Does

- Provides real-time contextual assistance (meetings, workflows, quick actions)
- Accessible instantly from the notch without interrupting user workflow
- Runs as a native macOS process leveraging Apple system APIs

## Key Behaviors

- **Meeting mode:** Real-time assistance during calls -- summarization, action items, context retrieval
- **Workflow mode:** Quick actions triggered from the notch -- search, commands, contextual suggestions
- **Always-on:** Persistent presence in the notch, zero-friction access

## Technical Notes

- Native macOS process (not Electron, not web-based)
- Leverages system APIs for deep OS integration
- This assistant is the only first-party functional module at launch

## Open Questions

- Which AI provider(s) to integrate with? (Local models, Claude API, OpenAI, etc.)
- How much context should the assistant have access to? (Screen content, clipboard, calendar, etc.)
- What's the interaction model? (Click notch to expand? Hover? Keyboard shortcut?)
