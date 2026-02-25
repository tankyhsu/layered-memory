# Current Task Snapshot

> Written by the agent at task start. Updated as work progresses.
> On session resume: read this file BEFORE anything else.
> On task complete: clear this file.

---

```yaml
task: <task name>
status: in_progress   # in_progress | blocked | waiting | done
started: YYYY-MM-DD HH:mm
deadline: null        # or YYYY-MM-DD

progress:
  - [ ] step one
  - [ ] step two

next_step: <what to do next>
blocked_by: null      # or describe the blocker

context: >
  Brief background: what this task is, why it matters,
  any key constraints or decisions already made.
```
