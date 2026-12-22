#!/usr/bin/env bash
# SPDX-License-Identifier: 0BSD OR CC0-1.0
#
# Comparison of three builds of one shard of the Mutopia Project: BASE,
# the commit before the generated footers, HEAD, the commit with them, and
# REPUB, the published sources of HEAD compiled without the catalog.  Each
# is a checkout in which make pack has run.  Writes tab-separated reports
# into OUT:
#
#   status.tsv   piece, status in BASE, HEAD, and REPUB
#   log-new.tsv  piece, line of the log of HEAD that BASE lacks
#   log-gone.tsv piece, line of the log of BASE that HEAD lacks
#   files.tsv    piece, file, only-base or only-head
#   pages.tsv    piece, PDF, pages in BASE, pages in HEAD
#   body.tsv     piece, PDF whose words of some page differ, leaving out
#                the words in the footer zone of the page in either build
#   footers.tsv  piece, PDF, footer zone of the first and last pages of
#                BASE, then of HEAD
#   midi.tsv     piece, MIDI file that differs
#   source.tsv   piece, yes when a published source of HEAD has the
#                generated footer
#   repub.tsv    piece, PDF, how REPUB differs from HEAD: bytes, text, or
#                pages, or the status of REPUB
#   lastpage.tsv piece, PDF of HEAD, ok when the full text of its last
#                page has the footer with the date, ID, typesetter, and
#                license that the metadata of the piece gives, else none
#                or what the footer lacks, then the footer or the end of
#                the page
#   thin.tsv     piece, PDF of HEAD, page, footer of the page that lacks
#                the date and ID or the typesetter
#   errors.tsv   piece, error message of a tool
#
# Usage: compare-shard.sh BASE HEAD REPUB OUT
set -uo pipefail
base=$1 head=$2 repub=$3 out=$4
mkdir --parents -- "$out/diffs"
tmp=$(mktemp --directory)
trap 'rm --recursive --force -- "$tmp"' EXIT
for report in status log-new log-gone files pages body footers midi source repub lastpage thin errors; do
  : >"$out/$report.tsv"
done

# Height of the footer zone at the bottom of each page, in points
zone=72
marker="tagline = \\markup \\override #'(baseline-skip . 2.4) \\center-column {"

status_of() {
  if [[ -f $1/build/meta/$2.scm ]]; then
    sed --quiet 's/^ (status \. \(.*\))$/\1/p' -- "$1/build/meta/$2.scm"
  else
    printf 'none\n'
  fi
}

# Output files of a piece in DIR copied into DEST, each zip unpacked into
# a directory of its name
expand() {
  local dir=$1 dest=$2 file
  mkdir --parents -- "$dest"
  for file in "$dir"/*; do
    [[ -e $file ]] || continue
    case $file in
      *.zip) unzip -q -o "$file" -d "$dest/$(basename -- "$file")" || true ;;
      *) cp -- "$file" "$dest/" ;;
    esac
  done
}

pages() { pdfinfo -- "$1" 2>/dev/null | sed --quiet 's/^Pages: *//p' || true; }
height() {
  pdfinfo -- "$1" 2>/dev/null |
    sed --quiet 's/^Page size: *[0-9.]* x \([0-9]*\).*/\1/p'  || true
}
# Text of the footer zone of every page, the pages ended by form feeds
zone_text() {
  local h
  h=$(height "$1")
  h=${h:-842}
  pdftotext -q -x 0 -y $((h - zone)) -W 100000 -H "$zone" -- "$1" - 2>/dev/null || true
}
# Lines of a page number and a word for each word of the full text FULL
# that is in neither footer zone of its page, ZONE1 and ZONE2, sorted
page_words() {
  awk -v RS='\f' '
    FILENAME == ARGV[1] || FILENAME == ARGV[2] {
      for (i = 1; i <= NF; i++) zone[FNR, $i] = 1
      next
    }
    { for (i = 1; i <= NF; i++) if (!((FNR, $i) in zone)) print FNR "\t" $i }
  ' "$1" "$2" "$3" | LC_ALL=C sort
}
# Text of the footer zone of page N, on one line
foot() {
  local h
  h=$(height "$1")
  h=${h:-842}
  pdftotext -q -f "$2" -l "$2" -x 0 -y $((h - zone)) -W 100000 -H "$zone" -- "$1" - 2>/dev/null |
    tr --squeeze-repeats '\n\f\t' ' ' | sed 's/^ *//; s/ *$//' || true
}
norm_log() {
  [[ -f $1 ]] || return 0
  sed --regexp-extended 's#/[^ :]*/tmp\.[A-Za-z0-9]+#TMP#g; s#/home/runner/work/[^ :]*/(_base|_repub)/#ROOT/#g; s#/home/runner/work/[^ :]*/MutopiaProject/#ROOT/#g' -- "$1" |
    LC_ALL=C sort --unique
}
listing() { (cd -- "$1" && find . -type f -name "$2" -printf '%P\n' | LC_ALL=C sort); }
# Header field NAME of the metadata of PIECE in HEAD
field() {
  grep --only-matching --max-count=1 -- "($2 \\. \"[^\"]*\")" "$head/build/meta/$1.scm" |
    sed 's/^([A-Za-z]* \. "\(.*\)")$/\1/' || true
}
# Rows of lastpage.tsv and thin.tsv for PDF of PIECE at PATH
check_footers() {
  local piece=$1 pdf=$2 path=$3 n text foot verdict
  local date id maintainer license
  date=$(field "$piece" publishDate)
  id=$(field "$piece" mutopiaId)
  maintainer=$(field "$piece" maintainer)
  license=$(field "$piece" license)
  n=$(pages "$path")
  text=$(pdftotext -q -f "${n:-1}" -l "${n:-1}" -- "$path" - 2>/dev/null |
    tr --squeeze-repeats '\n\f\t ' ' ')
  if [[ $text != *"Mutopia Project"* ]]; then
    verdict=none foot=${text: -160}
  else
    foot="Mutopia Project${text#*Mutopia Project}"
    foot=${foot:0:400}
    verdict=
    [[ -z $date || $foot == *"$date"* ]] || verdict+=,date
    [[ -z $id || $foot == *"/$id"* ]] || verdict+=,id
    [[ -z $maintainer || $foot == *" by "* ]] || verdict+=,maintainer
    [[ -z $license || $text =~ Creative\ Commons|GPL|free\ to\ distribute ]] || verdict+=,license
    verdict=${verdict#,}
    verdict=${verdict:-ok}
    foot=${foot:0:200}
  fi
  printf '%s\t%s\t%s\t%s\n' "$piece" "$pdf" "$verdict" "$foot" >>"$out/lastpage.tsv"
  pdftotext -q -- "$path" - 2>/dev/null | awk -v RS='\f' -v piece="$piece" -v pdf="$pdf" '
    {
      gsub(/[ \t\n]+/, " ")
      i = index($0, "Mutopia Project")
      if (!i) next
      f = substr($0, i, 400)
      if (f !~ /[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]\/[0-9]+/ || f !~ /Typeset using LilyPond by /)
        print piece "\t" pdf "\t" NR "\t" substr(f, 1, 200)
    }
  ' >>"$out/thin.tsv"
}
# Lines of the file or stream B that A lacks, in the order of B
missing_from() { awk 'FILENAME == ARGV[1] { seen[$0]; next } !($0 in seen)' "$1" "$2"; }

{
  find "$base/build/meta" -name '*.scm' -printf '%P\n'
  find "$head/build/meta" -name '*.scm' -printf '%P\n'
} | sed 's/\.scm$//' | LC_ALL=C sort --unique >"$tmp/pieces"

compare_piece() {
  local piece=$1 sb sh sr pdf mid pb ph kind
  sb=$(status_of "$base" "$piece")
  sh=$(status_of "$head" "$piece")
  sr=$(status_of "$repub" "$piece")
  printf '%s\t%s\t%s\t%s\n' "$piece" "$sb" "$sh" "$sr" >>"$out/status.tsv"
  missing_from <(norm_log "$base/build/logs/$piece.log") <(norm_log "$head/build/logs/$piece.log") |
    sed "s|^|$piece\t|" >>"$out/log-new.tsv"
  missing_from <(norm_log "$head/build/logs/$piece.log") <(norm_log "$base/build/logs/$piece.log") |
    sed "s|^|$piece\t|" >>"$out/log-gone.tsv"
  [[ $sh == ok ]] || return 0
  rm --recursive --force -- "$tmp/b" "$tmp/h" "$tmp/r"
  expand "$head/dist/ftp/$piece" "$tmp/h"
  if grep --recursive --quiet --fixed-strings --include='*.ly' --include='*.ily' \
    --include='*.lyi' -- "$marker" "$tmp/h"; then
    printf '%s\tyes\n' "$piece" >>"$out/source.tsv"
  else
    printf '%s\tno\n' "$piece" >>"$out/source.tsv"
  fi
  if [[ $sb == ok ]]; then
    expand "$base/dist/ftp/$piece" "$tmp/b"
    missing_from <(listing "$tmp/h" '*') <(listing "$tmp/b" '*') |
      sed "s|^|$piece\t|; s|\$|\tonly-base|" >>"$out/files.tsv"
    missing_from <(listing "$tmp/b" '*') <(listing "$tmp/h" '*') |
      sed "s|^|$piece\t|; s|\$|\tonly-head|" >>"$out/files.tsv"
  fi
  while IFS= read -r pdf; do
    ph=$(pages "$tmp/h/$pdf")
    check_footers "$piece" "$pdf" "$tmp/h/$pdf"
    if [[ -f $tmp/b/$pdf ]]; then
      pb=$(pages "$tmp/b/$pdf")
      [[ $pb == "$ph" ]] || printf '%s\t%s\t%s\t%s\n' "$piece" "$pdf" "$pb" "$ph" >>"$out/pages.tsv"
      pdftotext -q -- "$tmp/b/$pdf" "$tmp/full-b" 2>/dev/null || : >"$tmp/full-b"
      pdftotext -q -- "$tmp/h/$pdf" "$tmp/full-h" 2>/dev/null || : >"$tmp/full-h"
      zone_text "$tmp/b/$pdf" >"$tmp/zone-b"
      zone_text "$tmp/h/$pdf" >"$tmp/zone-h"
      page_words "$tmp/zone-b" "$tmp/zone-h" "$tmp/full-b" >"$tmp/words-b"
      page_words "$tmp/zone-b" "$tmp/zone-h" "$tmp/full-h" >"$tmp/words-h"
      if ! cmp --silent -- "$tmp/words-b" "$tmp/words-h"; then
        printf '%s\t%s\n' "$piece" "$pdf" >>"$out/body.tsv"
        diff -- <(uniq --count "$tmp/words-b") <(uniq --count "$tmp/words-h") | head --lines=60 \
          >"$out/diffs/${piece//\//_}__${pdf//\//_}.diff" || true
      fi
      printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$piece" "$pdf" "$(foot "$tmp/b/$pdf" 1)" \
        "$(foot "$tmp/b/$pdf" "$pb")" "$(foot "$tmp/h/$pdf" 1)" "$(foot "$tmp/h/$pdf" "$ph")" >>"$out/footers.tsv"
    else
      printf '%s\t%s\t\t\t%s\t%s\n' "$piece" "$pdf" "$(foot "$tmp/h/$pdf" 1)" \
        "$(foot "$tmp/h/$pdf" "$ph")" >>"$out/footers.tsv"
    fi
  done < <(listing "$tmp/h" '*.pdf')
  if [[ $sb == ok ]]; then
    while IFS= read -r mid; do
      [[ ! -f $tmp/b/$mid ]] || cmp --silent -- "$tmp/b/$mid" "$tmp/h/$mid" ||
        printf '%s\t%s\n' "$piece" "$mid" >>"$out/midi.tsv"
    done < <(listing "$tmp/h" '*.mid')
  fi
  if [[ $sr != ok ]]; then
    printf '%s\t\t%s\n' "$piece" "status-$sr" >>"$out/repub.tsv"
    [[ ! -f $repub/build/logs/$piece.log ]] ||
      cp -- "$repub/build/logs/$piece.log" "$out/diffs/${piece//\//_}__repub.log"
    return 0
  fi
  expand "$repub/dist/ftp/$piece" "$tmp/r"
  while IFS= read -r pdf; do
    if [[ ! -f $tmp/r/$pdf ]]; then
      printf '%s\t%s\tmissing\n' "$piece" "$pdf" >>"$out/repub.tsv"
    elif ! cmp --silent -- "$tmp/h/$pdf" "$tmp/r/$pdf"; then
      if [[ $(pages "$tmp/h/$pdf") != "$(pages "$tmp/r/$pdf")" ]]; then
        kind=pages
      elif ! cmp --silent <(pdftotext -q -- "$tmp/h/$pdf" -) <(pdftotext -q -- "$tmp/r/$pdf" -); then
        kind=text
      else
        kind=bytes
      fi
      printf '%s\t%s\t%s\n' "$piece" "$pdf" "$kind" >>"$out/repub.tsv"
      [[ $kind == bytes ]] ||
        diff <(pdftotext -q -- "$tmp/h/$pdf" -) <(pdftotext -q -- "$tmp/r/$pdf" -) | head --lines=60 \
          >"$out/diffs/${piece//\//_}__${pdf//\//_}.repub.diff" || true
    fi
  done < <(listing "$tmp/h" '*.pdf')
}

while IFS= read -r piece; do
  compare_piece "$piece" 2>"$tmp/errors"
  [[ ! -s $tmp/errors ]] || sed "s|^|$piece\t|" -- "$tmp/errors" >>"$out/errors.tsv"
done <"$tmp/pieces"
