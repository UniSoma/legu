---
id: lgu-01m495wxhj0e
title: forget --missing drops the missing records under a path
status: open
type: task
priority: 2
mode: afk
created: '2026-10-06T17:59:02.962908141Z'
updated: '2026-10-06T17:59:02.962908141Z'
parent: lgu-01m495s68zt2
tags:
- ready-for-agent
acceptance:
- title: forget --missing drops every missing review record and ticket reference in the store and reports the two counts separately
  done: false
- title: forget --missing DIR and forget --missing FILE drop only missing records stored under that path
  done: false
- title: A record that still anchors, including one that followed a rename and is stale, survives forget --missing
  done: false
- title: forget --missing PATH with no sidecar under PATH exits 1 and leaves the store unchanged
  done: false
- title: forget --missing on a store with nothing missing exits 0 and prints nothing missing
  done: false
- title: forget --missing --json reports the counts and the path
  done: false
- title: A sidecar left empty is removed; an unreadable sidecar it would rewrite is refused
  done: false
- title: In a signed store, verify passes after forget --missing
  done: false
- title: The README documents forget --missing
  done: false
- title: bb test and bb lint pass
  done: false
---

## Description

Missing records (spec: lgu-01m495s68zt2, ADR-0020). `forget` matches one file at a time, so deleting a directory of reviewed files leaves one forget per file. Add `forget --missing [PATH]`: PATH may name a file or a directory, and with none the whole repository is covered. It anchors every review record and ticket reference stored in a sidecar under PATH and drops the ones that resolve missing; anything that resolves elsewhere (reviewed, stale, moved, following a rename or an added file) is kept. It combines with neither a line range nor a plain forget target. Output: `forgot R review records, T ticket references under PATH`; `--json`: `{"forgot": {"regions": R, "tickets": T}, "path": PATH}`, path null when none was given. When PATH is given and no sidecar is stored under it, it fails as a forget that drops nothing fails. When nothing is missing it exits 0 and prints `nothing missing` (with `under PATH` when given). It refuses an unreadable sidecar it would rewrite, as every write does, removes a sidecar it empties, and leaves the signatures of the records it keeps alone. The README documents it.
