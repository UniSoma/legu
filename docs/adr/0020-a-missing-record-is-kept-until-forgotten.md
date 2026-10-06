# A missing record is kept until forgotten

A review record or ticket reference whose file is gone, and which no rename or
added file accounts for, stays in its sidecar until `forget` drops it. legu
never retires one on its own, not even after a commit deletes the file. Doing
so would make a reading command write to the store, which only the CLI's
writing commands do (ADR-0010), and it would throw away evidence a file
restored at the same path, or a block found later among added files, could
still anchor. The cost is that sidecars of deleted files stay in the store
until someone forgets them, so `status` reports every missing record rather
than letting them pile up unseen.

`forget --missing` drops the missing records under a path in one go, but keeps
those of a file that is still in the working tree and cannot be read. Such a
file has gone nowhere, and what stops legu reading it, a permission or a lock,
often passes; dropping its records would lose the review for good once it
does. A file deleted from the working tree, committed or not, has its records
dropped. The run says how many it kept, so a store still holding missing
records never reads as clean.

## Considered options

- Retire a record once a commit deletes its file and git reports no rename:
  the store stays clean, but `status` would rewrite sidecars, and a restore
  would find its review gone.
- Let `forget --missing` drop an unreadable file's records too: one rule for
  every missing record, but a passing permission problem would cost every
  review of the file.
