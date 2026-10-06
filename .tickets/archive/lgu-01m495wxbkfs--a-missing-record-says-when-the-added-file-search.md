---
id: lgu-01m495wxbkfs
title: A missing record says when the added-file search hit its limit
status: closed
type: task
priority: 2
mode: afk
created: '2026-10-06T17:59:02.771854211Z'
updated: '2026-10-06T19:14:17.726242065Z'
closed: '2026-10-06T19:14:17.726242065Z'
parent: lgu-01m495s68zt2
tags:
- ready-for-agent
acceptance:
- title: A record whose file is gone, with more than 1000 files added since its commit and its block in none of the searched ones, reports `file is gone; 1000 of N added files searched` in regions and stale
  done: true
- title: With 1000 or fewer added files, a missing record's reason stays `file is gone`
  done: true
- title: The README's anchoring steps describe the reason
  done: true
- title: bb test and bb lint pass
  done: true
external_refs:
- git:3fab87d37994b46e6cb0bd640952152a9b47d062
---

## Description

Missing records (spec: lgu-01m495s68zt2, ADR-0009). When a record's file is gone, anchoring searches at most 1000 files added since the record's commit for its block. When git reports more than that and the record ends up missing, its reason becomes `file is gone; 1000 of N added files searched`, N being the number git reported, so a reader knows the block may sit in a file legu did not look at. Below the limit the reason stays `file is gone`. The limit itself stays at 1000 and gets no override; the test commits 1001 small added files. The README's anchoring steps mention the reason.

## Notes

**2026-10-06T19:14:17.726242065Z**

A missing record whose added-file search hit the 1000-file limit says so in its reason. stale no longer lists missing records (lgu-01m495wxmtge), so the reason shows in regions and in status's missing block rather than in stale.
