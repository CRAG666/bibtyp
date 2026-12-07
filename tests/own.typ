#import "../src/data.typ": _data
#import "../src/table.typ": _alpha, _table
#import "../lib.typ": *

#let bib = read("fixtures/styles.bib")
#let data = _data(bib)
#let keys = (
  "lecun2015",
  "vaswani2017",
  "knuth1984tex",
  "knuth1984lp",
  "alvarez2020",
  "alonso2019",
  "beethoven1800",
  "iso2015",
  "many2022",
  "anon2021",
)

// labelalpha: one name, two or three, four or more, "and others"
#let alpha = _table(data, "alphabetic", "anyt", keys).entries
#assert.eq(alpha.lecun2015.label, "LBH15")
#assert.eq(alpha.vaswani2017.label, "Vas+17")
#assert.eq(alpha.knuth1984lp.label, "Knu84a")
#assert.eq(alpha.knuth1984tex.label, "Knu84b")
#assert.eq(alpha.many2022.label, "Smi+22")
#assert.eq(alpha.iso2015.label, "ISO9001") // shorthand
#assert.eq(alpha.anon2021.label, "An21") // no names: start of the title
#assert.eq(alpha.beethoven1800.label, "BM00") // "van" is not used

// numeric with nty: accents don't change the order (Alonso < Álvarez)
#let nty = _table(data, "numeric", "nty", keys)
#assert(nty.order.position(k => k == "alonso2019") < nty.order.position(k => k == "alvarez2020"))
#assert(nty.order.position(k => k == "alvarez2020") < nty.order.position(k => k == "beethoven1800"))
#assert.eq(nty.entries.at(nty.order.first()).label, "1")
// none: citation order
#assert.eq(_table(data, "numeric", "none", keys).order, keys)
// ydnt: newest first
#assert.eq(_table(data, "numeric", "ydnt", keys).order.first(), "many2022")

// authoryear: extradate in bibliography order
#let ay = _table(data, "authoryear", "nyt", keys).entries
#assert.eq(ay.knuth1984lp.extra, "a")
#assert.eq(ay.knuth1984tex.extra, "b")
#assert.eq(ay.lecun2015.extra, "")

// rendered documents: one refsection per style
#show: bibtyp.with(bytes(bib), style: "numeric", bib-initials: true)
= Numeric
#refsection[
  #textcite("lecun2015") and #parencite("knuth1984tex", "knuth1984lp", "lecun2015", supplement: [p. 2]). @vaswani2017. #parencite("who2023"). #supercite("lecun2015", "vaswani2017"). #citeyear("knuth1984lp"). #nocite("doe2018")
  #print-bibliography(title: [Numeric references])
  #print-bibliography(title: [Only articles], type: "article")
  #print-bibliography(title: [Keyword review], keyword: "review")
]

#[
  #show: bibtyp.with(bytes(bib), style: "alphabetic")
  = Alphabetic
  #refsection[
    #textcite("vaswani2017"), #parencite("knuth1984tex", "knuth1984lp", prenote: [see]), #textcite("iso2015"), #textcite("anon2021"). #fullcite("beethoven1800")
    #print-bibliography()
  ]
]

#[
  #show: bibtyp.with(bytes(bib), style: "authoryear", lang: "es")
  #set text(lang: "es")
  = Autor-año
  #refsection[
    #textcite("knuth1984tex"), #parencite("knuth1984lp", "knuth1984tex", "lecun2015"), #Textcite("beethoven1800"), #citeyear("knuth1984tex"), #textcite("alvarez2020", supplement: [pág. 3]). #nocite("*")
    #print-bibliography()
  ]
]

// Review fixes
#let plain(it) = if type(it) == str { it } else if it == [ ] { " " } else if (
  it.has("text")
) { it.text } else if it.has("children") {
  it.children.map(plain).join()
} else if it.has("body") { plain(it.body) } else { "" }
#let fixes = ```
@book{nolabel, author = {Zed, Zoe}, title = {Zoo}, shorthand = {AAA}, year = {2001}}
@book{labelled, author = {Knuth, Donald}, label = {DEK}, year = {1990}, title = {T}}
@misc{bare, year = {2000}}
@collection{eds, editor = {Roe, Ann and others}, title = {Many Eds}, year = {2010}}
@inbook{part, author = {Kim, Lee}, editor = {Roe, Ann}, title = {Part}, booktitle = {Whole}, year = {2011}}
@online{web, author = {{Site}}, author = {}, title = {Web}, year = {2020}, month = {mañana}, url = {https://x.org/~user/a--b}}
@book{empty, author = {}, editor = {Poe, Ed}, title = {Empty Author}, year = {2012}}
```.text
#let fdata = _data(fixes)
#let fkeys = ("labelled", "nolabel", "bare", "eds", "part", "web", "empty")
#assert.eq(_alpha((), false, none, "Foo bar", "1984–"), "Foo4–")
#let falpha = _table(fdata, "alphabetic", "anyt", fkeys)
#assert(falpha.order.position(k => k == "nolabel") < falpha.order.position(k => k == "labelled")) // "AAA", not "Zed01"
#assert.eq(falpha.entries.labelled.label, "DEK90")
#assert.eq(_table(fdata, "authoryear", "nyt", fkeys).entries.nolabel.shorthand, "AAA")
#let bib-options = (
  bib-et-al-min: none,
  bib-et-al-use-first: 1,
  bib-initials: false,
  use-prefix: false,
)
#let full(key, year: none) = plain(_driver(fdata, key, _locale("en"), bib-options, year: year))
#assert(full("eds").starts-with("Ann Roe et al., eds."))
#assert(full("part", year: "2011").contains("Ed. by Ann Roe"))
#assert(full("web").contains("https://x.org/~user/a--b"))
#assert(full("empty").starts-with("Ed Poe, ed."))

#[
  #let config = (
    source: bytes(fixes),
    style: "authoryear",
    sorting: "nyt",
    lang: "en",
    multi-delim: auto,
    dashed: true,
    data: (:),
    bib: bib-options,
  )
  #show: bibtyp.with(bytes(fixes), style: "authoryear")
  #let check(payload, expected) = context assert.eq(
    plain(_bibtyp(
      config,
      fdata,
      (prenote: none, supplement: none, capital: false) + payload,
      _locale("en"),
      _rs-here(),
    )),
    expected,
  )
  #refsection[
    #parencite("nolabel", "bare") #citeurl("web")
    #check((command: "parencite", keys: ("nolabel", "bare")), "(AAA; bare 2000)")
    #check((command: "textcite", keys: ("nolabel",)), "Zed (AAA)")
    #check((command: "citeyear", keys: ("nolabel",)), "AAA")
    #print-bibliography()
  ]
]
