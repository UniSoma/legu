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

## Considered options

- Retire a record once a commit deletes its file and git reports no rename:
  the store stays clean, but `status` would rewrite sidecars, and a restore
  would find its review gone.
