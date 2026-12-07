#import "frame.typ": code-block, frame
#import "../lib.typ": *
#show: frame
#grid(
  columns: (1fr, 1fr),
  gutter: 6mm,
  code-block(read("example-native.txt")),
  {
    show: bibtyp.with(read("refs.bib", encoding: none))
    [#textcite("krizhevsky2012") trained a deep network on ImageNet. #citeauthor("lecun2015") reviewed the field, and #textcite("hochreiter1997", supplement: [p. 1740]) introduced the LSTM @hochreiter1997.]
    bibliography("refs.bib", style: "ieee", title: [References])
  },
)
