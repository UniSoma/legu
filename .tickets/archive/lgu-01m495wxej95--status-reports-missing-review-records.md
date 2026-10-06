---
id: lgu-01m495wxej95
title: status reports missing review records
status: closed
type: task
priority: 2
mode: afk
created: '2026-10-06T17:59:02.866286332Z'
updated: '2026-10-06T19:14:17.921757963Z'
closed: '2026-10-06T19:14:17.921757963Z'
parent: lgu-01m495s68zt2
tags:
- ready-for-agent
acceptance:
- title: After a committed deletion of a reviewed file, status prints a missing block naming the record, its recorded range and its reason
  done: true
- title: status --json carries a top-level missing array whose items have path, start, end, reason and original
  done: true
- title: With nothing missing, status prints no missing block and --json carries an empty missing array
  done: true
- title: status PATH lists only missing records stored under PATH
  done: true
- title: Coverage numbers are the same with and without missing records
  done: true
- title: A missing ticket reference appears in the tickets block and not in the missing block
  done: true
- title: The README documents the missing block and the missing array
  done: true
- title: bb test and bb lint pass
  done: true
external_refs:
- git:90463271ddc16911e3be0852c04daba6c3bcce5c
---

## Description

Missing records (spec: lgu-01m495s68zt2, ADR-0020). `status` says nothing about review records whose files are gone, though CONTEXT.md says a missing record is reported. Add a block of missing review records after the tickets block in text output, and a top-level `missing` array next to `tickets` in `--json`. Each item carries `path`, `start`, `end` (the bounds the record was made with; null for an opaque record), `reason`, and `original` shaped as `regions` shapes a record's provenance. The block and the array are filtered by the `status PATH` prefix, as tickets are. Coverage numbers do not change, and missing ticket references stay in the tickets block with state `missing` rather than appearing here too. The README documents the block and the JSON.

## Notes

**2026-10-06T19:14:17.921757963Z**

status prints a MISSING block of review records whose files are gone, and --json carries a top-level missing array, filtered by the status path.
