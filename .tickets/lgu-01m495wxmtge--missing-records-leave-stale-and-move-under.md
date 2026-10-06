---
id: lgu-01m495wxmtge
title: Missing records leave stale and move under MISSING in the Emacs list
status: open
type: task
priority: 2
mode: afk
created: '2026-10-06T17:59:03.061895871Z'
updated: '2026-10-06T17:59:03.061895871Z'
parent: lgu-01m495s68zt2
tags:
- ready-for-agent
acceptance:
- title: After a committed deletion of a reviewed file, stale and stale --json list nothing for it
  done: false
- title: The Emacs list shows the record under a MISSING heading below STALE and not under STALE
  done: false
- title: The MISSING heading follows the list's path scope
  done: false
- title: The row action on a missing record forgets it and the list redraws without the row
  done: false
- title: An Emacs integration test drives the real legu through mark, delete, list, forget
  done: false
- title: bb test and bb lint pass
  done: false
deps:
- lgu-01m495wxej95
---

## Description

Missing records (spec: lgu-01m495s68zt2, ADR-0011). `stale` lists missing records as `missing` next to the stale lines, though a missing record is not a state any line can be in and there is nothing to re-read; the Emacs list inherits this under its STALE heading. Stop `stale` emitting missing resolutions, in text and `--json`. In the Emacs list, add a MISSING heading below STALE fed from the `missing` array of the `status` snapshot, drawn in the existing missing face and following the list's path scope; a row's action forgets the record at its stored path and range through the CLI and redraws. STALE stops drawing missing rows. The CLI and Emacs halves land together, so missing records never vanish from Emacs in between.
