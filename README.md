<!-- SPDX-License-Identifier: 0BSD OR CC0-1.0 -->

# Mutopia Project: regressions of the generated footers (#1204)

Compares every piece of MutopiaProject/MutopiaProject engraved before and
after pull request #1204, which generates the footer of each piece from
its header fields, on 16 `ubuntu-latest` shards, then the website and the
books of the head.  Each shard also compiles the published sources of
the head without the catalog, which should print the same footers.

- `.github/workflows/mutopia-footers-regressions.yml` builds HEAD from the
  caches that `pages.yml` saved when HEAD was deployed on `master`, so
  push HEAD to `master` first and wait for the deployment.  The base comes
  from the `base-shard-*` artifacts of run `BASE_RUN`, which are kept for
  3 days; to build the base again, check it out into `_base` and run
  `make pack` there, as commit 16d6b62 does.
- `compare-shard.sh BASE HEAD REPUB OUT` writes the reports that its
  header lists: statuses, new and gone log lines, output files, page
  counts, PDFs whose words of some page differ outside the footer zones,
  the footers of the first and last pages, MIDI files that differ, and
  how the published sources differ from the build.

## Runs

- 50174438974: base 963bbb3ab, head a469d88aa, all jobs succeeded.
  1,814 pieces engrave at both, 291 fail at both, 23 engrave only at the
  head, none fails only at the head.  MIDI identical.  The published
  sources of 20 PDFs printed another footer than the build, because the
  build wrote one footer per piece into the source after a field line,
  and 5 pieces printed a footer without date, ID, or license, because
  the header on their last page lacked the fields.
- 50198687812: same base, head 4dac44d56, with each score file's own
  footer written after its `\version` and the fields given to the 5
  pieces.  All jobs succeeded.  Statuses, page counts (111 PDFs of 101
  pieces), and layout changes (1,451 PDFs) as in the first run.  Every
  published source prints the same text as the build; the PDFs of
  `BrownCJ/bridge` and `RootGF/o_morning_star_m`, which print no footer,
  differ in bytes only.  The MIDI files of `TchaikovskyPI/O35/tchai_op35`
  gain the title as the name of the sequence.  The books are the same as
  in the first run.

## Notes

- A log line repeats in another piece's log when only its file, line, or
  Guile module number moves, so `log-new.tsv` and `log-gone.tsv` hold
  pairs that differ in those numbers alone; strip `FILE:LINE:COLUMN:`
  before comparing.  The Fontconfig cache warnings come from the runner.
- In the first attempt, `comm` stopped with "file 2 is not in sorted
  order" in 13 shards; `compare-shard.sh` now uses awk with
  `FILENAME == ARGV[1]`, which also holds for an empty first file, where
  `NR == FNR` does not.
- pdftotext prints the bullet of the footer as `·` in some fonts.
