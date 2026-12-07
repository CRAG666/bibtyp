#let frame(code, body) = {
  set page(width: 18cm, height: auto, margin: 6mm, fill: white)
  set text(size: 9.5pt)
  set par(justify: true)
  show heading: set text(size: 10pt)
  show raw: set text(size: 7.6pt)
  grid(
    columns: (1fr, 1fr),
    gutter: 6mm,
    block(
      fill: luma(244),
      inset: 3mm,
      radius: 3pt,
      width: 100%,
      raw(code.trim(), lang: "typ", block: true),
    ),
    body,
  )
}
