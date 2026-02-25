---
name: layered-memory
description: >
  Persistent, token-efficient agent memory using a file-system layered approach.
  Activates when starting tasks, resuming sessions, hitting errors, or when the
  user asks about past work. Applies the OS memory-paging model to keep context
  lean while maintaining unlimited long-term recall.
---

# Layered Memory

**Core principle**: Context window = RAM (limited). File system = disk (scalable for local workloads). Page in only what you need.

---

## Memory Layers

| Layer | File | Always in context? | Purpose |
|-------|------|--------------------|---------|
| 💎 Long-term | `~/openclaw/MEMORY.md` | ✅ Yes (target ~500 tok, hard cap ~800 tok) | Curated facts, preferences, decisions |
| 📅 Daily log | `~/openclaw/memory/YYYY-MM-DD.md` | ❌ Load on demand | Raw events of the day |
| 📋 Task snapshot | `~/openclaw/current-task.md` | ❌ Load on demand | Current task state (re-entrancy) |
| 📚 Lessons | `~/openclaw/memory/lessons/*.md` | ❌ Load on demand | Categorized learnings |

---

## Protocol: Four Operations

### `remember` — Write to memory
**When**: After significant events, decisions, errors, completions.
**Where**:
- Routine events → `memory/YYYY-MM-DD.md`
- Lasting insights/preferences → `MEMORY.md` (curated, keep short)
- Task state → `current-task.md`

**Format for daily log**:
```
## HH:MM — <topic>
<1-3 sentences: what happened, what was decided, what failed>
```

---

### `recall` — Read from memory
**When to trigger**:
- Before starting any new task → search for past experience
- When hitting an error → search for similar past errors
- When resuming a session → read `current-task.md`
- When user asks about past work → search daily logs

**How**:
```bash
# Keyword search (always available)
grep -r "keyword" ~/openclaw/memory/

# Semantic search (if OpenViking or similar is configured)
~/.openclaw/skills/openviking-memory/search "query" --max-results 5
```

**Fallback**: If no results, proceed without — do not hallucinate past context.

---

### `summarize` — Distill memory
**When**: Periodically (weekly, or when daily logs exceed ~50 entries).
**Process**:
1. Read recent daily logs
2. Extract: recurring patterns, confirmed preferences, important decisions
3. Append distilled insights to `MEMORY.md`
4. Keep `MEMORY.md` under ~500 tokens target (hard cap: ~800 tokens); prune stale entries

**Rule**: Raw → daily file first. Distill → `MEMORY.md` periodically. Never skip layers.

---

### `forget` — Clean up memory
**When**:
- User explicitly requests deletion
- Entry is older than TTL (default: 90 days for daily logs)
- Task is completed → clear `current-task.md`

**How**: Move to `memory/archive/` rather than delete (recoverable).

---

## Task Snapshot (Re-entrancy)

For any task taking >10 minutes or spanning multiple sessions, write a snapshot:

```yaml
# ~/openclaw/current-task.md
task: <task name>
status: in_progress | blocked | waiting | done
started: <datetime>
deadline: <datetime or null>
progress:
  - [x] completed step
  - [ ] pending step
next_step: <what to do next>
blocked_by: <blocker or null>
context: <brief background>
```

**On session start**: Check if `current-task.md` exists. If yes, read it before anything else.
**On task complete**: Clear the file (set status: done, then delete content).

---

## Trigger Rules (When This Skill Activates)

| Situation | Action |
|-----------|--------|
| User starts a new task | `recall` — search for relevant past experience |
| Agent hits an error (2nd time same error) | `recall` — search error history |
| Session starts, `current-task.md` exists | `recall` — read task snapshot |
| Significant decision made | `remember` — log to daily file |
| Task completed | `remember` + clear `current-task.md` |
| User says "remember this" | `remember` — log immediately |
| User asks "did we / have we ever..." | `recall` — search memory |

---

## Setup

Run `./setup.sh` to initialize the file structure. See README.md for details.
