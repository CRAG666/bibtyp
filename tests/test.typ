#import "../src/parse.typ": (
  _decode, _parse-bib, _parse-name, _parse-names, _plain, _split-names,
)
#import "../src/data.typ": _data
#import "../src/drivers.typ": _locale
#import "../lib.typ": *
#import "../lib.typ": _names, _title

// The commands as plain values, to assert on the parsed data.
#let api(source, lang: "en", ..options) = {
  let data = _data(source, ..options)
  let locale = _locale(lang)
  let names(key, capital) = _names(data, str(key), locale, capital: capital, italic: true)
  (
    citeauthor: key => names(key, false),
    Citeauthor: key => names(key, true),
    citeyear: key => (data.year)(str(key)),
    citefield: (key, name) => (data.text)(str(key), name),
    citetitle: (key, full: false) => {
      let short = if not full { (data.text)(str(key), "shorttitle") }
      if short != none { short } else { (data.text)(str(key), "title") }
    },
    citeurl: key => link((data.text)(str(key), "url")),
  )
}

// LaTeX escapes
#assert.eq(_decode("Jo\\~{a}o"), "João")
#assert.eq(_decode("Pawe\\l{} P{\\l}awiak"), "Paweł Pławiak")
#assert.eq(_decode("Garc\\'{\\i}a"), "García")
#assert.eq(
  _decode("M{\\\"u}ller Gr{\\`e}ve Dvo{\\v r}{\\'a}k"),
  "Müller Grève Dvořák",
)
#assert.eq(
  _decode("\\c{c} \\c c \\H{o} \\k{a} \\r{a} \\^{e} \\=a \\.z \\u{g}"),
  "ç ç ő ą å ê ā ż ğ",
)
#assert.eq(_decode("Stra\\ss e {\\o} {\\aa} {\\AE} \\oe{}"), "Straße ø å Æ œ")
#assert.eq(
  _plain("\\emph{Deep} {L}earning \\& {AI} -- 50\\% \\_x"),
  "Deep Learning & AI – 50% _x",
)
#assert.eq(
  _plain("\n    {PPG}-based authentication: A\n    review\n  "),
  "PPG-based authentication: A review",
)

// names (BibTeX rules)
#assert.eq(_split-names("{Barnes and Noble} and Doe, J. AND Roe"), (
  "{Barnes and Noble}",
  "Doe, J.",
  "Roe",
))
#assert.eq(_parse-name("Smith, John"), (
  family: "Smith",
  given: "John",
  prefix: "",
  suffix: "",
))
#assert.eq(_parse-name("John Smith"), (
  family: "Smith",
  given: "John",
  prefix: "",
  suffix: "",
))
#assert.eq(_parse-name("Smith"), (
  family: "Smith",
  given: "",
  prefix: "",
  suffix: "",
))
#assert.eq(_parse-name("Smith,"), (
  family: "Smith",
  given: "",
  prefix: "",
  suffix: "",
))
#assert.eq(_parse-name("Doe, Jr., John"), (
  family: "Doe",
  given: "John",
  prefix: "",
  suffix: "Jr.",
))
#assert.eq(_parse-name("Ludwig van Beethoven"), (
  family: "Beethoven",
  given: "Ludwig",
  prefix: "van",
  suffix: "",
))
#assert.eq(_parse-name("de la Cruz, Juan"), (
  family: "Cruz",
  given: "Juan",
  prefix: "de la",
  suffix: "",
))
#assert.eq(_parse-name("Juan Martínez de la Cruz"), (
  family: "Cruz",
  given: "Juan Martínez",
  prefix: "de la",
  suffix: "",
))
#assert.eq(_parse-name("{von der Berg}, Karl"), (
  family: "von der Berg",
  given: "Karl",
  prefix: "",
  suffix: "",
))
#assert.eq(_parse-name("D.~E. Knuth"), (
  family: "Knuth",
  given: "D. E.",
  prefix: "",
  suffix: "",
))
#assert.eq(_parse-name("{\\'E}mile {\\\"u}ber"), (
  family: "über",
  given: "Émile",
  prefix: "",
  suffix: "",
))

// parser: header scan only, case-insensitive fields, @string macros with #,
// month macros, `@` inside a field and @comment blocks
#let parsed = _parse-bib(
  "@string{jn = {Journal}}\n@STRING(pre = \"Proc. \")\n@Article{a, AUTHOR = \"Doe, J.\", Year = 2019}\n@online{c, url = {https://x.org/@me{1}}, author = {Ann Lee}}\n@comment{year = 1999}",
)
#assert.eq(parsed.index.keys(), ("a", "c"))
// file order is kept and a repeated key keeps its first definition
#let repeated = "@misc{first, title = {1}}\n@misc{x2020, title = {2}}\n@misc{dup, title = {A}}\n@misc{y2040, title = {3}}\n@misc{dup, title = {B}}\n@misc{last, title = {4}}"
#assert.eq(_parse-bib(repeated).index.keys(), (
  "first",
  "x2020",
  "dup",
  "y2040",
  "last",
))
#assert.eq(
  (api(repeated, lang: "en").citefield)("dup", "title"),
  "A",
)
#assert.eq(parsed.macros.jn, "Journal")
#assert.eq(parsed.macros.pre, "Proc. ")
#assert.eq(parsed.macros.jan, "1")

#let bib = ```
@string{jn = {J. Test}}
@collection{parent, editor = {Roe, Ann and Poe, Ed}, title = {Big Book}, publisher = {P}, year = {2010}}
@incollection{child, title = {Chapter}, crossref = {parent}, pages = {1--2}}
@xdata{pub, year = {2001}}
@article{withx, author = {Kim, Lee}, title = {X}, journal = jn # { Letters}, xdata = {pub}, month = mar}
@article{nested, author = {Lee, Kim and Park, Jae}, title = {The {{NASA}} {\'E}cole \& more}, shorttitle = {{NASA}}, journal = {J}, year = {2017}}
@article{others, author = {Smith, John and others}, title = {C}, journal = {J}, year = {2022}}
@article{corp, author = {{Barnes and Noble}}, title = {B}, journal = {J}, year = {2021}}
@article{date, author = {Wu, Li}, title = {F}, journal = {J}, date = {2016-05-01}, url = {https://ex.org/a\_b}}
@article{von, author = {van Beethoven, Ludwig}, title = {G}, journal = {J}, year = {1800}}
@article{same1, author = {Smith, Anna and Brown, Bob and Clark, Cy}, title = {H}, journal = {J}, year = {2015}}
@article{same2, author = {Smith, Zoe and Brown, Bob and Clark, Cy}, title = {I}, journal = {J}, year = {2015}}
@article{list1, author = {Gray, Al and Hill, Bo and Ito, Cy}, title = {J}, journal = {J}, year = {2015}}
@article{list2, author = {Gray, Al and Hill, Bo and Jones, Di and Kay, Ed}, title = {K}, journal = {J}, year = {2015}}
@article{short, author = {World Health Organization}, shortauthor = {WHO}, title = {L}, journal = {J}, year = {2020}}
@misc{hash, author = {Sharp, C.}, title = {C# and {F#}}, url = {https://x.org/#top}, year = {2021}}
```.text
#let c = api(bib, lang: "en")
// `#` inside braces is not a concatenation
#assert.eq((c.citetitle)("hash"), "C# and F#")
#assert.eq((c.citeurl)("hash"), link("https://x.org/#top"))
// the .bib as bytes (read(..., encoding: none)) gives the same results
#let cb = api(bytes(bib), lang: "en")
#assert.eq((cb.citeauthor)("child"), (c.citeauthor)("child"))
#assert.eq((cb.citefield)("withx", "journal"), "J. Test Letters")
#assert.eq((cb.citefield)("nested", "title"), (c.citefield)("nested", "title"))
#assert.eq((c.citeauthor)("child"), "Roe and Poe") // editor inherited through crossref
#assert.eq((c.citeyear)("child"), "2010")
#assert.eq((c.citefield)("child", "booktitle"), "Big Book") // title -> booktitle
#assert.eq((c.citetitle)("child"), "Chapter") // the parent title is not inherited as title
#assert.eq((c.citeyear)("withx"), "2001") // xdata
#assert.eq((c.citefield)("withx", "journal"), "J. Test Letters") // @string + #
#assert.eq((c.citefield)("withx", "month"), "3")
#assert.eq((c.citetitle)("nested"), "NASA") // shorttitle, as \citetitle
#assert.eq((c.citetitle)("nested", full: true), "The NASA École & more")
#assert(repr((c.citeauthor)("others")).contains("et al."))
#assert.eq((c.citeauthor)("corp"), "Barnes and Noble")
#assert.eq((c.citeyear)("date"), "2016")
#assert.eq((c.citeauthor)("von"), "Beethoven")
#assert.eq((c.citeauthor)("short"), "WHO")
#assert.eq(
  (api(bib, lang: "en", use-prefix: true).citeauthor)("von"),
  "van Beethoven",
)
#assert.eq(
  (api(bib, lang: "en", use-prefix: true).Citeauthor)("von"),
  "Van Beethoven",
)
#assert.eq((api(bib, lang: "es").citeauthor)("nested"), "Lee y Park")
#assert.eq(
  (api(bib, lang: "en", et-al-min: 99).citeauthor)("same1"),
  "Smith, Brown, and Clark",
)
#assert.eq(
  (api(bib, lang: "es", et-al-min: 99).citeauthor)("same1"),
  "Smith, Brown y Clark",
)
#assert(
  repr(
    (api(bib, lang: "en", et-al-use-first: 2).citeauthor)("same1"),
  ).contains("Smith, Brown"),
)
// uniquename / uniquelist
#let unique = api(
  bib,
  lang: "en",
  unique-name: "init",
  unique-list: true,
)
#assert(repr((unique.citeauthor)("same1")).contains("A. Smith"))
#assert(repr((unique.citeauthor)("same2")).contains("Z. Smith"))
#assert.eq((unique.citeauthor)("list1"), "Gray, Hill, and Ito")
#assert(repr((unique.citeauthor)("list2")).contains("Gray, Hill, Jones"))
#assert.eq((unique.citeauthor)("nested"), "Lee and Park")

// identical lists can't be told apart: both stay truncated; a third list that
// shares the first two names extends all three up to where they differ
#let lists = ```
@article{twin1, author = {Ross, Ann and Sun, Bo and Tan, Cy and Ura, Di}, title = {A}, journal = {J}, year = {2001}}
@article{twin2, author = {Ross, Ann and Sun, Bo and Tan, Cy and Ura, Di}, title = {B}, journal = {J}, year = {2002}}
@article{near, author = {Ross, Ann and Sun, Bo and Vey, Ed}, title = {C}, journal = {J}, year = {2003}}
@article{far, author = {Ross, Ann and Wu, Fe and Xi, Go}, title = {D}, journal = {J}, year = {2004}}
@article{full1, author = {Kay, Alan}, title = {E}, journal = {J}, year = {2005}}
@article{full2, author = {Kay, Alice}, title = {F}, journal = {J}, year = {2006}}
@article{full3, author = {Kay, Bob}, title = {G}, journal = {J}, year = {2007}}
@string{who = {Old}}
@string{who = {New}}
@xdata{base, year = {1999}}
@xdata{left, xdata = {base}}
@xdata{right, xdata = {base}}
@article{diamond, author = {Dia, Mond}, title = {H}, journal = who, xdata = {left, right}}
```.text
#let u = api(
  lists,
  lang: "en",
  unique-list: true,
  unique-name: "full",
)
#assert.eq(
  repr((u.citeauthor)("twin1")),
  "sequence([Ross, Sun, Tan], [ ], emph(body: [et al.]))",
)
#assert.eq(
  repr((u.citeauthor)("twin2")),
  "sequence([Ross, Sun, Tan], [ ], emph(body: [et al.]))",
)
#assert.eq((u.citeauthor)("near"), "Ross, Sun, and Vey")
#assert.eq(
  repr((u.citeauthor)("far")),
  "sequence([Ross, Wu], [ ], emph(body: [et al.]))",
) // one more name than it shares with near
#assert.eq((u.citeauthor)("full1"), "Alan Kay") // same initial as Alice: full name
#assert.eq((u.citeauthor)("full2"), "Alice Kay")
#assert.eq((u.citeauthor)("full3"), "B. Kay") // initial is enough
#assert.eq((u.citeyear)("diamond"), "1999")
#assert.eq((u.citefield)("diamond", "journal"), "New") // a redefined @string wins

#let fx = api(read("fixtures/cancelable.bib"), et-al-min: 99)
#let fx-ini = api(read("fixtures/cancelable.bib"), et-al-min: 99, initials: true)
#let fx-etal = api(read("fixtures/cancelable.bib"))
#let citeauthor-fx = fx.citeauthor

#assert.eq((fx.citeyear)(<Patel2015>), "2015")
#assert.eq((fx.citeyear)(<KrivokucaHahn2026>), "2026")
// surname-only (default)
#assert.eq(citeauthor-fx(<Rathgeb2011>), "Rathgeb and Uhl")
#assert.eq(citeauthor-fx(<Farago2019>), "Faragó, Groza, Ivanciu, and Hintea")
#assert.eq(citeauthor-fx(<Sakr2022>), "Sakr, Pławiak, Tadeusiewicz, and Hammad")
#assert.eq(
  citeauthor-fx(<Hammad2026>),
  "Hammad, Meshoul, Bacanin, Pławiak, and Fadl",
)
#assert.eq(
  citeauthor-fx(<Aguilar2025>),
  "Aguilar, Martínez-Cruz, Ramírez-Gutiérrez, and Morales-Sandoval",
)
#assert.eq(citeauthor-fx(<Sancho2018>), "Sancho, Alesanco, and García")
#assert.eq(citeauthor-fx(<Pinto2017>), "Pinto, Cardoso, Lourenço, and Carreiras")
// editor-only entry falls back to the editors
#assert.eq(
  citeauthor-fx(<KrivokucaHahn2026>),
  "Krivokuća Hahn, Gomez-Barrero, Ross, and Marcel",
)
#assert.eq((fx-ini.citeauthor)(<Rathgeb2011>), "C. Rathgeb and A. Uhl")
#assert.eq(
  (fx-ini.citeauthor)(<Aguilar2025>),
  "D. Aguilar, A. Martínez-Cruz, K. A. Ramírez-Gutiérrez, and M. Morales-Sandoval",
)
// default et-al-min: 3 -> "First et al."
#assert(repr((fx-etal.citeauthor)(<Aguilar2025>)).contains("Aguilar"))
#assert(repr((fx-etal.citeauthor)(<Aguilar2025>)).contains("et al."))
#assert.eq(
  (fx.citetitle)(<Rathgeb2011>),
  "A survey on biometric cryptosystems and cancelable biometrics",
)
#assert.eq(
  (fx.citetitle)("Aguilar2025"),
  "PPG-based biometric authentication: A review on architectures, datasets, attacks and security challenges",
)
#assert.eq(
  (fx.citetitle)(<KrivokucaHahn2026>),
  "Handbook of Biometric Template Protection: Motivation, Methods and Metrics",
)
// \citetitle: quoted for articles, italic for books
#let fx-data = _data(read("fixtures/cancelable.bib"))
#assert.eq(
  _title(fx-data, "KrivokucaHahn2026"),
  emph("Handbook of Biometric Template Protection: Motivation, Methods and Metrics"),
)

// rendered forms with the native bibliography (must compile)
#show: bibtyp.with(read("fixtures/cancelable.bib", encoding: none), et-al-min: 99)
#set text(lang: "es")
#textcite(<Aguilar2025>). Several: #textcites("Rathgeb2011", "Sakr2022"). Grouped: #parencites("Rathgeb2011", "Sakr2022", "Hammad2026"); #cites("Farago2019", "Pinto2017"); auto #autocite("Sancho2018"). Super#supercite("Patel2015") and foot#footcite("Rathgeb2011") and full#footfullcite("Sakr2022"). Title: #citetitle("Rathgeb2011"). Field: #citefield("Rathgeb2011", "journal"). Prenote: #parencite("Patel2015", prenote: [véase]).
#nocite("Pinto2017", "Sancho2018")
Auto-language: #citeauthor(<Rathgeb2011>).

// @key of a .bib entry becomes a cite; refs to document labels stay refs
#set heading(numbering: "1.")
= Section <sec>
See @sec, @Patel2015 and @Hammad2019[p. 10]. Native: #cite(<Patel2015>, form: "prose").
#bibliography("fixtures/cancelable.bib", style: "ieee")
