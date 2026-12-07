#import "frame.typ": frame
#import "../lib.typ": bibtyp
#show: frame.with(read("example-numeric.txt"))
#let (textcite, citeauthor) = bibtyp(read("refs.bib", encoding: none))

#textcite("krizhevsky2012") trained a deep network on ImageNet. #citeauthor("lecun2015") reviewed the field, and #textcite("hochreiter1997", supplement: [p. 1740]) introduced the LSTM.

#bibliography("refs.bib", style: "ieee", title: [References])
