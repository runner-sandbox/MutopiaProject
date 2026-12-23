# Mutopia #1204, #1209, and #1219 merged into the strict CI stack

MutopiaProject/MutopiaProject#1204, and #1204 with #1209 and #1219, each
merged into `strict-ci` at aad495bf8, the head of the stack that ends in
#1221, and checked as that stack checks a pull request: 16 jobs on
`ubuntu-latest` engrave a shard each, one job builds the website and runs
`make --keep-going check`, `nix flake check` runs on `ubuntu-latest` and
`macos-latest`, and `piece build --changed` builds the pieces that differ
from `strict-ci` in the Nix sandbox.  The test commits are ancestors of
this branch, and the workflow names them.

The merge of #1204 conflicts in 219 files: 203 hunks are taglines that
the stack fixes and #1204 removes, 16 are the movements of
`MussorgskyM/pictures-at-an-exhibition` that #1180 moves into .ily files,
whose headers take the date and ID of #1204, and one is
`HaydnFJ/O76/op76-n1`, whose `1/defs.ily` the stack moves up.  In 14
files both sides change a line that #1204 keeps, such as the license
version and the syntax of a copyright markup, and the merge keeps both
changes.  The merge of #1209 and #1219 conflicts in 12 Chopin files,
where the stack updates the `\version` next to a removed `lastupdated`.

## Runs

- <https://github.com/runner-sandbox/MutopiaProject/actions/runs/51199405064>,
  at 1fe8cbe3a and 63b86d2e9: 2 of 2130 pieces fail in both trees.
  `BrownCJ/september` fails on `ly:export`, as the test merge kept only
  the change of #1204 on the line of its copyright notice.
  `BachJS/BWV1002/partita-1` fails the footer check of #1204: its parts
  include the movements by names that `string-append` joins, so the
  build takes each of the 24 movement files, such as `1-violin.ly`, for a
  score, and the parts read these score files.  On the stack alone these
  24 files engrave as PDFs of their own, and the metadata of the piece
  has an empty header, that of `1-cello.ly`.  `nix flake check` passes on
  both systems; `piece build --changed` fails only on september.
- <https://github.com/runner-sandbox/MutopiaProject/actions/runs/51207932920>,
  at 1086da6d5 and afe7b6e36, with both sides kept in the 14 files and
  the 24 movement files of partita-1 renamed to .ily: every job passes.
  2130 pieces engrave and none fails in both trees,
  `make --keep-going check` passes, and partita-1 engraves `violin.pdf`,
  `viola.pdf`, and `cello.pdf` with the header of `header.ly`.
