---
id: lgu-01m495wx8fjd
title: A deleted or unreadable file is not eligible
status: open
type: task
priority: 2
mode: afk
created: '2026-10-06T17:59:02.671376761Z'
updated: '2026-10-06T17:59:02.671376761Z'
parent: lgu-01m495s68zt2
tags:
- ready-for-agent
acceptance:
- title: After a plain rm of a reviewed tracked file, status has no row for it and its lines count nowhere
  done: false
- title: The records of that file resolve missing with reason `file is gone`, as after a committed deletion
  done: false
- title: Restoring the file brings its records back as reviewed
  done: false
- title: A tracked file legu cannot read has no row in status or next, is named once on stderr, and its records resolve missing with reason `file is unreadable`
  done: false
- title: regions on a deleted or unreadable tracked path reports its condition and eligible false
  done: false
- title: The README no longer says a tracked missing or unreadable file remains eligible
  done: false
- title: bb test and bb lint pass
  done: false
---

## Description

Missing records (spec: lgu-01m495s68zt2, ADR-0006, ADR-0020). An eligible file is a tracked file present and readable in the working tree and not excluded by the store's ignore list (CONTEXT.md). Today a tracked file deleted from the working tree but not committed, or one legu cannot read, shows in `status` as an eligible file of 0 lines, "fully reviewed"; an unreadable file with no records vanishes from the numbers without a word. Drop both from the eligible files, so they have no row in `status` or `next` and their records are missing, and name each unreadable file in one stderr warning per run, in the style of the existing warning for an unreadable sidecar. `regions` on such a path keeps reporting its condition and `eligible: false`. Remove the README sentence saying a tracked missing or unreadable file remains eligible.
