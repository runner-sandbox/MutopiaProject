<!-- SPDX-License-Identifier: 0BSD OR CC0-1.0 -->

# Mutopia Project: regressions of the generated footers (#1204)

Compares every piece of MutopiaProject/MutopiaProject engraved before and
after pull request #1204, which generates the footer of each piece from
its header fields, on 16 `ubuntu-latest` shards, then the website and the
books of the head.  Each shard also compiles the published sources of
the head without the catalog, which should print the same footers.

- `.github/workflows/mutopia-footers-regressions.yml` checks out BASE and
  HEAD from MutopiaProject/MutopiaProject, so both must be pushed there,
  and builds each of them in full on every shard.  Earlier versions built
  HEAD from the caches that `pages.yml` saved when HEAD was deployed on
  `master`, or took the base from the shard artifacts of an earlier run.
- `compare-shard.sh BASE HEAD REPUB OUT` writes the reports that its
  header lists: statuses, new and gone log lines, output files, page
  counts, PDFs whose words of some page differ outside the footer zones,
  the footers of the first and last pages, MIDI files that differ, and
  how the published sources differ from the build.  It also checks the
  full text of the last page of each PDF of HEAD against the date, ID,
  typesetter, and license of the metadata of the piece, and lists the
  footers of HEAD that lack the date and ID or the typesetter.  The step
  "Check the footers of HEAD" fails the shard when either check lists a
  PDF.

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
- Later runs compared each revision of #1204 during its review, each on
  the base of its time, and all succeeded but one:
  - 50236559125 (`31b3371`), the review fixes against the rewritten
    manual-wiki branch.
  - 50286541528 (`cd08464`) failed in "Build the published sources of
    HEAD" on most shards, as the step stripped the catalog options by
    their bare names; 50329994514 (`758b77f`) strips them by their full
    paths.
  - 50337308045, 50388255336, 50427321299, 50457094646, 50461237391,
    50485405862, 50511788390, 50540371601, 50546057915, and 50569949044,
    one for each revision that the commit subjects of this branch name.
- 50578764898 (`9ea68a8`): base fb3031c83, the head of #1194, and head
  82d0652e9, the run that the Testing section of #1204 reports.  1,814
  pieces engrave at both, 291 fail at both, 23 engrave only at the head,
  and none fails only at the head.  The republish table is empty, the
  MIDI files differ only in `TchaikovskyPI/O35/tchai_op35`, 111 PDFs of
  101 pieces change their page count, and the books keep theirs, with
  one footer for each piece.
- #1204 reached 28334d944 on the same base.  Since 82d0652e9 it
  changed only in documentation, comments, and commit messages, the
  README of `LullyJB/LWV43/lwv43`, two taglines of pieces that fail at
  both, the date of `SatieE/Gnossienne/no_2`, and the check of the score
  files that a book reads, which is made for each book.  The 15 pieces
  that engrave with several `\book` blocks in a score file, engraved
  locally at 82d0652e9 and at the end, keep their published sources and
  metadata.
- 50699718339 (`0bedb64`): base f7393dde0, the head of #1194 rebased
  onto master ced93cfb1, and head 1d5579b16, #1204 rebased onto it, the
  run that the Testing section of #1204 reports.  All jobs succeeded.
  1,815 pieces engrave at both, 290 fail at both, 23 engrave only at the
  head, and none fails only at the head.  The republish table is empty,
  the MIDI files differ only in `TchaikovskyPI/O35/tchai_op35`, 120 PDFs
  of 106 pieces change their page count, and the books keep theirs, with
  one footer for each piece.  #1204 then changed only in three comments
  of `build-aux/engrave-piece.sh`, to 6cd83f19c.
- 50744272742 (`2014a70`): base cf4e44275, the head of #1209, and head
  a3fc6712c, #1219, which removes the `lastupdated` fields.  Shard 1
  failed on a download from cache.nixos.org and passed when run again.
  Statuses are the same (1,838 engrave, 290 fail).  Of the 9,182 files
  of the build, only the published sources of the 674 changed pieces
  that engrave differ, but for the A4 PDFs of `MozartWA/KV250/kv250`,
  where a line ends 0.01 pt apart in the two builds.  The logs of
  `BachJS/BWV828/4-Partita`, whose PDFs are the same, report one rest
  collision in place of another.
- 51068981814 (`0403271`): base 5f90fd8c5, the head of #1204 then, and
  as head ccc86e041, the first 8 commits of #1204, with the patches of
  the 8 commits that fix the footers of 86 pieces, the first run with
  the footer checks.  Both site jobs succeeded.  The footer check failed
  in 7 shards: on the pieces that #1209 fixes, on the 5 unpublished
  pieces without a date or ID, on `BachJS/BWV854/BWV854_Praeludium_IX_rh`
  without a typesetter, and on the 18 PDFs of the parts of
  `MozartWA/KV488/Mozart-KV488`, whose empty last bookpart, which
  LilyPond skipped, kept the tagline off the last page.  #1204 then
  removed that bookpart.
- 51130031330 (`b368f7a`): base e47a25fe0, master, and head a25ab9010,
  #1204 with the fixes, rebased onto it.  1,817 pieces engrave at both,
  290 fail at both, 23 engrave only at the head, and none fails only at
  the head.  The footer check failed in the same 7 shards, on the same
  pieces but KV488.  The published source of
  `BachJS/BWV988/bwv-988-guitar` printed its footers without the ID, as
  the build dropped the `mutopiaId` line that its `\fromproperty` form
  reads; #1204 then kept it.
- 51139779749 (`7699d8f`): base e47a25fe0 and head 0b2d61683, the run
  that the Testing section of #1204 reports.  The reports match those of
  the last run, but that the published source of bwv-988-guitar prints
  the text of the build, with glyphs less than a hundredth of a point
  apart, and that the logs of `BachJS/BWV656/bwv656`,
  `BachJS/BWV828/4-Partita`, and `RegerM/O138/nachtlied` report other
  rest collisions.  The footer check failed in the same 7 shards, and
  both site jobs succeeded.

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
- `footers.tsv` reads only the bottom 72 pt of each page, so it shows no
  footer for landscape pages or footers placed higher, such as those of
  `MontePd`; engravings of those pieces show complete footers.
