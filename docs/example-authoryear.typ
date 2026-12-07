#import "frame.typ": frame
#import "../lib.typ": bibtyp
#show: frame.with(read("example-authoryear.txt"))
#let (textcite, parencite) = bibtyp(
  read("refs.bib", encoding: none),
  cite-style: "authoryear",
)

#textcite("krizhevsky2012") trained a deep network on ImageNet #parencite("lecun2015"). #textcite("knuth1984lp", supplement: [p. 97]) described literate programming; #textcite("knuth1984tex") wrote the manual of TeX.

#bibliography("refs.bib", style: "apa", title: [References])
