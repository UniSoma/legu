---
id: lgu-01m495wxmtge
title: Missing records leave stale and move under MISSING in the Emacs list
status: closed
type: task
priority: 2
mode: afk
created: '2026-10-06T17:59:03.061895871Z'
updated: '2026-10-06T19:14:18.500523358Z'
closed: '2026-10-06T19:14:18.500523358Z'
parent: lgu-01m495s68zt2
tags:
- ready-for-agent
acceptance:
- title: After a committed deletion of a reviewed file, stale and stale --json list nothing for it
  done: true
- title: The Emacs list shows the record under a MISSING heading below STALE and not under STALE
  done: true
- title: The MISSING heading follows the list's path scope
  done: true
- title: The row action on a missing record forgets it and the list redraws without the row
  done: true
- title: An Emacs integration test drives the real legu through mark, delete, list, forget
  done: true
- title: bb test and bb lint pass
  done: true
deps:
- lgu-01m495wxej95
external_refs:
- git:5eda51f71899a83ee473c758a0228807be99e2de
---

## Description

Missing records (spec: lgu-01m495s68zt2, ADR-0011). `stale` lists missing records as `missing` next to the stale lines, though a missing record is not a state any line can be in and there is nothing to re-read; the Emacs list inherits this under its STALE heading. Stop `stale` emitting missing resolutions, in text and `--json`. In the Emacs list, add a MISSING heading below STALE fed from the `missing` array of the `status` snapshot, drawn in the existing missing face and following the list's path scope; a row's action forgets the record at its stored path and range through the CLI and redraws. STALE stops drawing missing rows. The CLI and Emacs halves land together, so missing records never vanish from Emacs in between.

## Notes

**2026-10-06T19:14:18.500523358Z**

stale lists only stale lines. The Emacs list shows missing records under a MISSING heading fed by status, and forgets a record from its row.
