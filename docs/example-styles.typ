#import "frame.typ": code-block, frame
#import "../lib.typ": *
#show: frame
#code-block(read("example-styles.txt"))
#let sample(style) = {
  show: bibtyp.with(read("refs.bib", encoding: none), style: style)
  refsection[
    #textcite("krizhevsky2012") trained a deep network on ImageNet #parencite("lecun2015", "hochreiter1997", prenote: [see]). #textcite("knuth1984lp", supplement: [p. 97]) described literate programming; #textcite("knuth1984tex") wrote the manual of TeX.
    #print-bibliography(title: none)
  ]
}
#for style in ("numeric", "alphabetic", "authoryear") {
  v(3mm)
  block(stroke: (top: 0.5pt + luma(180)), inset: (top: 2.5mm), width: 100%)[
    #text(size: 8pt, fill: luma(90), raw("style: \"" + style + "\""))
    #v(-1mm)
    #sample(style)
  ]
}
