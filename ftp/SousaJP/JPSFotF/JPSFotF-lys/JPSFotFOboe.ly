\version "2.26.0"
\include "JPSFotF.ly"

#(set-global-staff-size 15)
\paper {
  obsolete-between-system-padding = #1  system-system-spacing.padding = #(/ obsolete-between-system-padding staff-space)  score-system-spacing.padding = #(/ obsolete-between-system-padding staff-space)
}

\header {
  title = "The Fairest of the Fair"
  subtitle = "March"
  composer = "John Philip Sousa"
  mutopiacomposer = "SousaJP"
  instrument = "Oboe"
  date = "1908"
  source = "John Church, 1908"
  style = "March"
  license = "CC0-1.0"
  maintainer = "Garrett Fitzgerald"
  maintainerEmail = "gfitzger@nyx.net"
  maintainerWeb = "http://blog.donnael.com/"
  publishDate = "2009-05-31"
  mutopiaId = "1643"
}

\score {
  \new Staff \with { printPartCombineTexts = ##f } {
    <<
      \set Staff.midiInstrument = "oboe"
      \once \override Score.RehearsalMark.self-alignment-X = #-1
      \clef treble
      \time 2/4
      \mark "Marziale"
      \partCombine \oboeOne \oboeTwo
    >>
  }

  \layout {}
  \midi {
    \tempo 4 = 120
  }
}
