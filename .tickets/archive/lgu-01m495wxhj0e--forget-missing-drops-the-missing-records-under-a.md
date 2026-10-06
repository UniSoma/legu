---
id: lgu-01m495wxhj0e
title: forget --missing drops the missing records under a path
status: closed
type: task
priority: 2
mode: afk
created: '2026-10-06T17:59:02.962908141Z'
updated: '2026-10-06T19:14:18.127521081Z'
closed: '2026-10-06T19:14:18.127521081Z'
parent: lgu-01m495s68zt2
tags:
- ready-for-agent
acceptance:
- title: forget --missing drops every missing review record and ticket reference in the store and reports the two counts separately
  done: true
- title: forget --missing DIR and forget --missing FILE drop only missing records stored under that path
  done: true
- title: A record that still anchors, including one that followed a rename and is stale, survives forget --missing
  done: true
- title: forget --missing PATH with no sidecar under PATH exits 1 and leaves the store unchanged
  done: true
- title: forget --missing on a store with nothing missing exits 0 and prints nothing missing
  done: true
- title: forget --missing --json reports the counts and the path
  done: true
- title: A sidecar left empty is removed; an unreadable sidecar it would rewrite is refused
  done: true
- title: In a signed store, verify passes after forget --missing
  done: true
- title: The README documents forget --missing
  done: true
- title: bb test and bb lint pass
  done: true
external_refs:
- git:b290c87d43e5834156b36a6ef2b59d6f911bf791
---

## Description

Missing records (spec: lgu-01m495s68zt2, ADR-0020). `forget` matches one file at a time, so deleting a directory of reviewed files leaves one forget per file. Add `forget --missing [PATH]`: PATH may name a file or a directory, and with none the whole repository is covered. It anchors every review record and ticket reference stored in a sidecar under PATH and drops the ones that resolve missing; anything that resolves elsewhere (reviewed, stale, moved, following a rename or an added file) is kept. It combines with neither a line range nor a plain forget target. Output: `forgot R review records, T ticket references under PATH`; `--json`: `{"forgot": {"regions": R, "tickets": T}, "path": PATH}`, path null when none was given. When PATH is given and no sidecar is stored under it, it fails as a forget that drops nothing fails. When nothing is missing it exits 0 and prints `nothing missing` (with `under PATH` when given). It refuses an unreadable sidecar it would rewrite, as every write does, removes a sidecar it empties, and leaves the signatures of the records it keeps alone. The README documents it.

## Notes

**2026-10-06T18:07:57.975320890Z**

Spec change (see the spec's note of 2026-10-06): forget --missing keeps records whose reason is `file is unreadable`. Lands after lgu-01m495wx8fjd merges, since that ticket introduces the reason.

**2026-10-06T19:14:18.127521081Z**

forget --missing [PATH] drops the missing review records and ticket references under PATH. Records of unreadable files are kept and counted under kept, per the spec's note.
