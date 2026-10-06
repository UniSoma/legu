---
id: lgu-01m495s68zt2
title: Missing records get their own place in status and a bulk forget
status: closed
type: feature
priority: 2
mode: afk
created: '2026-10-06T17:57:00.831245570Z'
updated: '2026-10-06T19:14:18.595194789Z'
closed: '2026-10-06T19:14:18.595194789Z'
tags:
- ready-for-agent
external_refs:
- git:307d91ff31314469e42e80fbf04856ddc3e078f7
---

## Problem Statement

When a reviewed file is deleted, legu keeps its review records, which is
right: they are evidence a human made, and a file restored at the same path,
or a block found later in a file added since, can still anchor them. But a
reader has no good way to see those records or to clean them up:

- `status` says nothing about them. Its coverage is correct, since missing
  records count toward nothing, but a reader looking at `status` cannot tell
  the store is holding records for files that are gone.
- `stale` lists them as `missing` next to the stale lines, although a missing
  record is not a state any line can be in and there is nothing left to
  re-read. `next` then says "everything is reviewed and current".
- A tracked file deleted from the working tree but not yet committed shows in
  `status` as an eligible file of 0 lines, "fully reviewed". A tracked file
  legu cannot read (permissions) does the same, and if it has no records it
  vanishes from the numbers without a word.
- When the search for a moved block among files added since the record's
  commit hits its limit of 1000 added files, the record reports a plain
  `file is gone`, with no hint that the search was cut short.
- `forget` takes one file at a time. Deleting a directory of 200 reviewed
  files leaves 200 `forget` calls to make.
- The Emacs list shows missing records under STALE, inheriting the same
  confusion, and the only thing to do with one is forget it.

## Solution

Missing records get a place of their own and a way out, and stop
impersonating stale lines.

- `status` reports every missing review record under the path it was given,
  in a block of its own, in text and in `--json`. Coverage numbers do not
  change.
- `stale` lists only stale lines. Missing records leave it.
- A tracked file that is deleted from the working tree, or that legu cannot
  read, is not an eligible file: it has no row and no lines. Its records are
  missing. An unreadable file is named in a warning on stderr.
- When the added-file search hits its limit, a missing record's reason says
  how many of how many added files were searched.
- `forget --missing [PATH]` drops every missing review record and ticket
  reference stored under PATH, the whole repository by default, and nothing
  that still anchors anywhere.
- The Emacs list shows missing records under a MISSING heading of their own,
  fed by `status`, and forgets the record on the row's action.

The rule that missing records are kept until forgotten is ADR-0020. The
vocabulary (Missing, Eligible file, Forget) is in CONTEXT.md.

## User Stories

1. As a reviewer, I want `status` to list the review records whose files are
   gone, so that I know the store still holds evidence for code that no
   longer exists.
2. As a reviewer, I want each missing record in `status` to show where it was
   recorded and why it is missing, so that I can tell a deleted file from an
   unreadable one.
3. As a reviewer, I want `status PATH` to list only the missing records stored
   under PATH, so that the block follows the same scope as the rest of the
   output.
4. As a reviewer, I want the missing block to leave the coverage numbers
   alone, so that the three numbers still describe only eligible lines.
5. As a reviewer, I want `status` with no missing records to print no missing
   block, so that a clean store reads as clean.
6. As a script author, I want `status --json` to carry a top-level `missing`
   array, so that I can find missing records without parsing text.
7. As a script author, I want each item of that array to carry `path`,
   `start`, `end`, `reason` and `original`, shaped as `regions` shapes a
   record, so that one parser reads both.
8. As a script author, I want `missing` to be an empty array when nothing is
   missing, so that I never have to test for its absence.
9. As a reviewer, I want `stale` to list only lines I can re-read, so that its
   output is a reading list and nothing else.
10. As a reviewer, I want `stale --json` to carry no `missing` items, so that
    every item in it is a stale range.
11. As a reviewer, I want a file I deleted but have not committed to drop out
    of `status`, so that it is not shown as a fully reviewed file of 0 lines.
12. As a reviewer, I want the records of that file to be reported missing,
    exactly as after a committed deletion, so that the working tree is the
    only thing legu measures against (ADR-0006).
13. As a reviewer, I want restoring that file to bring its records back as
    reviewed, so that deleting and restoring a file loses nothing.
14. As a reviewer, I want a tracked file legu cannot read to be left out of
    the eligible files, so that its unknown lines are not counted as anything.
15. As a reviewer, I want legu to name an unreadable file on stderr, so that a
    file with no records does not silently vanish from the numbers.
16. As a reviewer, I want the records of an unreadable file reported missing
    with the reason `file is unreadable`, so that I can tell it from a
    deleted one.
17. As a reviewer, I want a missing record whose added-file search hit its
    limit to say `file is gone; 1000 of N added files searched`, so that I
    know the block may exist in a file legu did not look at.
18. As a reviewer, I want a missing record whose search did not hit the limit
    to keep the reason `file is gone`, so that the longer reason means
    something when it appears.
19. As a reviewer, I want `forget --missing` to drop every missing review
    record and ticket reference in the store, so that I can clean up after a
    large deletion in one command.
20. As a reviewer, I want `forget --missing PATH` to drop only the missing
    records stored under PATH, file or directory, so that I can clean up one
    deleted directory and keep the rest.
21. As a reviewer, I want `forget --missing` never to drop a record that still
    anchors anywhere, whether in place, moved, renamed or stale, so that
    running it can only remove what `status` lists as missing.
22. As a reviewer, I want `forget --missing` to report review records and
    ticket references in separate counts, so that I can see it dropped
    tickets that the `status` missing block does not list.
23. As a reviewer, I want `forget --missing PATH` to fail when no sidecar is
    stored under PATH, so that a mistyped path does not pass for a clean one.
24. As a script author, I want `forget --missing` on a store with nothing
    missing to exit 0 and say `nothing missing`, so that a cleanup step can
    run on every build.
25. As a script author, I want `forget --missing --json` to report both
    counts and the path, so that a script can log what it dropped.
26. As a reviewer, I want a sidecar left empty by `forget --missing` to be
    removed from the store, as any forget removes one, so that deleted files
    leave nothing behind once forgotten.
27. As a reviewer in a signed store, I want `forget --missing` to leave the
    signatures of every record it keeps untouched, so that `verify` still
    passes afterwards.
28. As a reviewer, I want `forget --missing` to refuse to write when a
    sidecar it would rewrite cannot be read, as other writes do, so that it
    never destroys records it could not parse.
29. As an Emacs user, I want missing records shown under a MISSING heading
    below STALE in the list, so that they are visible where I look for things
    that need attention.
30. As an Emacs user, I want STALE in the list to hold only stale lines, so
    that every row under it opens a line I can read.
31. As an Emacs user, I want the row action on a missing record to forget it,
    so that I can clear it without leaving Emacs.
32. As an Emacs user, I want the list to redraw after that forget, so that the
    row disappears as soon as the record is gone.
33. As an Emacs user, I want the MISSING heading to follow the list's path
    scope, so that it behaves like the other headings.
34. As a reader of the README, I want it to describe the missing block, the
    eligibility of deleted and unreadable files, the limit's reason text and
    `forget --missing`, so that the documentation matches what legu does.

## Implementation Decisions

- Missing records are kept until forgotten; nothing retires them on its own,
  and no reading command writes to the store (ADR-0020, ADR-0010).
- Missing is a property of a record, never a state of a line. Ticket
  references can be missing too.
- **`status`.** A new block of missing review records follows the tickets
  block in text output. In `--json`, a top-level `missing` array sits next to
  `tickets`. Each item:

  ```json
  {"path": "a.txt", "start": 1, "end": 2,
   "reason": "file is gone",
   "original": {"path": "a.txt", "start": 1, "end": 2, "commit": "…",
                "timestamp": "…", "reviewer": "…"}}
  ```

  `start` and `end` are the bounds the record was made with, since a missing
  record has no current location. `original` repeats them so items match the
  record shape `regions` returns. An opaque record has null bounds. The array
  is filtered by the `status PATH` prefix, as `tickets` is. `coverage` gets
  no missing count. Missing ticket references are not in this block; they
  keep appearing in the tickets block with state `missing`.
- **`stale`.** A resolution whose state is missing is no longer emitted, in
  text or in `--json`.
- **Eligibility.** An eligible file is a tracked file present and readable in
  the working tree and not excluded by the store's ignore list. A tracked file
  that is missing or unreadable in the working tree is dropped from the
  eligible files, which drops its row from `status` and `next`. Each
  unreadable file is named in one stderr warning per run, in the style of the
  existing warning for an unreadable sidecar. `regions` on such a path keeps
  reporting its condition (`missing` or `unreadable`) and `eligible: false`.
  The README sentence saying such a file stays eligible is removed.
- **The added-file limit.** The search among files added since a record's
  commit stays at 1000. When git reports more added files than that and the
  record ends up missing, its reason becomes
  `file is gone; 1000 of N added files searched`, N being the number git
  reported. Below the limit the reason stays `file is gone`.
- **`forget --missing [PATH]`.** A flag on `forget`, with an optional path
  argument that may name a file or a directory; with no path it covers the
  whole repository. It anchors every review record and ticket reference
  stored in a sidecar under PATH and drops the ones whose resolution is
  missing. A record that resolves anywhere else (reviewed, stale, moved, or
  following a rename or an added file) is kept. It combines with neither a
  line range nor a plain forget target.
  - Output: `forgot R review records, T ticket references under PATH`.
    `--json`: `{"forgot": {"regions": R, "tickets": T}, "path": PATH}`, with
    the path null when none was given.
  - When PATH is given and no sidecar is stored under it, it fails with the
    same exit and message style as a forget that drops nothing.
  - When nothing is missing, it exits 0 and prints `nothing missing` (with
    `under PATH` when one was given); `--json` reports zero counts.
  - It refuses an unreadable sidecar it would rewrite, as every write does,
    and removes a sidecar left empty.
- **Emacs list.** A MISSING heading below STALE, fed from the `missing` array
  of the `status` snapshot rather than from `stale`. Its rows use the
  existing missing face, follow the list's path scope, and their action
  forgets the record at its stored path and range through the CLI, then
  redraws. The STALE heading stops drawing missing rows.
- `stale` and the Emacs list change together, so that missing records never
  vanish from Emacs in between.

## Testing Decisions

- A good test drives legu the way a user does and asserts only what a user
  sees: stdout, `--json`, stderr, the exit code, and the store's files. No
  test reaches into legu's functions.
- **The CLI suite** (the black-box suite that runs the real script in a
  scratch git repo) covers the `status` missing block in text and JSON, path
  filtering, an empty `missing` array, `stale` without missing items,
  deleted-but-uncommitted and unreadable files dropping out of `status`, the
  unreadable warning, restoring a deleted file, the limit's reason, and every
  `forget --missing` case: whole store, a directory, a file, records that
  still anchor surviving, a rename-followed stale record surviving, separate
  counts, the refusal for an unknown path, exit 0 on a clean store, `--json`,
  sidecar removal, an unreadable sidecar refused, and signatures of kept
  records left alone.
  - Prior art: the forget cases (a forget that drops nothing fails, forget
    across two records), the case that finds a record in a file added since,
    the case that keeps signatures of other records through forget and
    supersede, and the cases that refuse an unreadable sidecar.
  - The limit test commits 1001 small added files in one commit. It is slow
    but needs no seam into the script; legu gets no override for the limit.
- **The Emacs suite** covers the MISSING heading through an integration test
  that drives the real legu: mark a file, delete it, open the list, find the
  record under MISSING and not under STALE, run the row's forget, and find
  the row gone.
  - Prior art: the integration test that tells stale from missing through
    `regions`, and the list tests over persisted sidecars.
- `bb test` and `bb lint` pass.

## Out of Scope

- Retiring missing records on their own, at commit time or at any other time
  (ADR-0020).
- A plain `forget DIR` that drops every record under a directory whether or
  not it still anchors.
- Raising the added-file limit, or making it configurable.
- A missing count in the coverage numbers, or any hint about missing records
  in `next`.
- Following content moved between two files that both still exist (a known
  limit).
- A binary file renamed and rewritten still reports missing (a known limit).

## Further Notes

- Agreed in a grilling session on 2026-10-06. The decisions behind it are in
  ADR-0020 and in CONTEXT.md's Missing, Eligible file and Forget entries,
  written in the same session.
- Observed today in a scratch repo: after `git rm a.txt && git commit`,
  `status` is silent about `a.txt`, `stale` prints
  `a.txt:1-2  missing  (file is gone)`, and `next` prints "everything is
  reviewed and current". After a plain `rm b.txt`, `status` lists `b.txt` as
  0 lines, "fully reviewed".

## Notes

**2026-10-06T18:07:57.873078734Z**

Decided 2026-10-06: forget --missing keeps the records of an unreadable file (reason `file is unreadable`). The file still exists and the cause is often passing, so dropping them would lose evidence for good. A file deleted from the working tree, committed or not, is still forgotten. It still removes only what status lists as missing.

**2026-10-06T19:14:18.595194789Z**

Missing records have their own block in status and a bulk forget --missing, and no longer show up in stale. Deleted and unreadable files are no longer eligible. Code-review fixes made unreadable opaque files report file is unreadable and made forget --missing report what it kept.
