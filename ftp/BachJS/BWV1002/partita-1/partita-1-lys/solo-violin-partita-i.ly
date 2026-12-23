\version "2.24.3"
\include "header.ly"

\paper {
  line-width = 180.\mm
}

I = #(string-append "1-" instr ".ily")
II = #(string-append "2-" instr ".ily")
III = #(string-append "3-" instr ".ily")
IV = #(string-append "4-" instr ".ily")
V = #(string-append "5-" instr ".ily")
VI = #(string-append "6-" instr ".ily")
VII = #(string-append "7-" instr ".ily")
VIII = #(string-append "8-" instr ".ily")

\include \I
\include \II
\include \III
\include \IV
\include \V
\include \VI
\include \VII
\include \VIII
