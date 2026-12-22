\version "2.11.26"

#(set-global-staff-size 18)

\paper {
  %#(define page-breaking optimal-page-breaks)
  ragged-last-bottom = ##f
  between-system-padding = 0\in
  between-system-spacing = 0\in
  print-page-number = ##t
  print-first-page-number = ##f

  bookTitleMarkup = ##f
  scoreTitleMarkup = \markup {
    \column {
      " "
      \fill-line { \override #'(font-size . 4) \bold \fromproperty #'header:piece }
      " "
    }
  }
}

\header {
  mutopiatitle = "Divine Liturgy of St. John Chrysostom"
  mutopiacomposer = "Ippolitov-IvanovM"
  mutopiapoet = ""
  mutopiaopus = "Op. 37, No. 1"
  mutopiainstrument = "Voice (SATB)"
  date = "19th century"
  source = "P. Jurgenson, 1903"
  style = "Romantic"
  license = "CC0-1.0"
  maintainer = "Daniel Johnson"
  maintainerEmail = "il.basso.buffo at gmail dot com"
  lastupdated = "2007-11-10"
  publishDate = "2007-11-17"
  mutopiaId = "1162"
}

\markup {
  \column {
    " " " " " " " " " " " "
    " " " " " " " " " " " "
    \fill-line { \override #'(font-size . 15) \typewriter "ЛИТѸРГІѦ" }
    " " " "
    \fill-line { \override #'(font-size . 10) "СВ. ІОАННА ЗЛАТОУСТА" }
    " " " "
    \fill-line { \override #'(font-size . 5)  "для четырехголоснаго смѣшаннаго хора." }
    " " " "
    \fill-line { \override #'(font-size . 3) "МУЗЫКА" }
    " "
    \fill-line { \override #'(font-size . 9) \sans \bold "М. Ипполитова-Иванова." }
    " "
    \fill-line { \override #'(font-size . 3)  "Op. 37" }
  }
}
\pageBreak
\include "ippolitov-ivanov-liturgy/01-great-litany.ly"
\pageBreak
\include "ippolitov-ivanov-liturgy/02-bless-the-lord-o-my-soul.ly"
\include "ippolitov-ivanov-liturgy/03-little-litany.ly"
\include "ippolitov-ivanov-liturgy/04-only-begotten.ly"
\include "ippolitov-ivanov-liturgy/05-little-litany.ly"
\include "ippolitov-ivanov-liturgy/06-beatitudes.ly"
\include "ippolitov-ivanov-liturgy/07-little-entrance.ly"
\markup { \column { " " " " " " " " " " } }
\include "ippolitov-ivanov-liturgy/08-at-epistle.ly"
\pageBreak
\include "ippolitov-ivanov-liturgy/09-at-gospel.ly"
\pageBreak
\include "ippolitov-ivanov-liturgy/10-cherubic.ly"
\include "ippolitov-ivanov-liturgy/11-after-cherubic.ly"
\include "ippolitov-ivanov-liturgy/12-nicene-creed.ly"
\include "ippolitov-ivanov-liturgy/13-a-mercy-of-peace.ly"
\include "ippolitov-ivanov-liturgy/14-we-praise-thee.ly"
\include "ippolitov-ivanov-liturgy/15-it-is-truly-meet.ly"
\pageBreak
\include "ippolitov-ivanov-liturgy/16-lords-prayer.ly"
\include "ippolitov-ivanov-liturgy/17-communion-verse.ly"
\include "ippolitov-ivanov-liturgy/18-blessed-is-he.ly"
