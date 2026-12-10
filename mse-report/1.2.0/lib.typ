// HES-SO MSE course report.
//
// Pick the language with the `lang` parameter of `#conf`. It sets the text
// language Typst itself works in, which drives hyphenation, quotation marks and
// its own supplements (`Tableau`/`Table`, `Figure`), and it picks the fixed
// strings and the numbering style below.

// Fixed strings and numbering styles, one table per language the template can
// be set to. French numbers carry a trailing period ("1.", "1.1."), English
// ones do not; French numbers its appendices with Roman numerals.
#let report-labels = (
  fr: (
    page: "1 sur 1",
    colon: " : ",
    nested: "1.1.",
    suffix: ".",
    appendices: "Annexes",
    appendix: "annexe",
    appendix-numbering: "I",
  ),
  en: (
    page: "1 of 1",
    colon: ": ",
    nested: "1.1",
    suffix: "",
    appendices: "Appendices",
    appendix: "Appendix",
    appendix-numbering: "A",
  ),
)

// Set by `#appendix`, read by the heading show rule of `#conf`.
#let _in-appendix = state("mse-report:in-appendix", false)

/// Lay out a report.
///
/// - title (content, str, none): shown on the title block and in the header.
/// - subtitle (content, str, none): line under the title.
/// - authors (dictionary, array): one author, or an array of them. Each is a
///   dictionary with a `name`, an `affiliation` and an `email`.
/// - date (content, str, none): shown in the page footer.
/// - lang (str): "fr" or "en"; sets the text language, the fixed strings and
///   the numbering style.
/// - outline (bool): set a table of contents after the title block, followed
///   by a page break.
/// - outline-depth (int, none): deepest heading level it lists.
/// - numbering (str, function, none): heading numbering. "nested" numbers
///   sections and their subsections ("1", "1.1" in English, "1.", "1.1." in
///   French). "flat" leaves level-1 headings unnumbered and numbers level-2
///   headings straight through the document ("1", "2" or "1.", "2."), for a
///   handout whose questions run on across its parts. Any other value is a
///   Typst numbering pattern or function, used as is.
#let conf(
  title: none,
  subtitle: none,
  authors: (),
  date: none,
  lang: "fr",
  outline: true,
  outline-depth: 2,
  numbering: none,
  content,
) = {
  // A typo would otherwise pass silently and leave the document in the wrong
  // language.
  assert(
    lang in report-labels,
    message: "unknown language \"" + lang + "\", expected one of ("
      + report-labels.keys().join(", ") + ")",
  )
  let labels = report-labels.at(lang)

  // Before `set page`: the header and the footer inherit the text styles in
  // effect where the page is set up, so a later `set text` would leave them
  // hyphenating and quoting in the wrong language.
  set text(lang: lang)
  set par(justify: true)

  // An unnumbered heading does not step the heading counter, so with "flat"
  // the level-2 count never restarts at a level-1 heading.
  set heading(numbering: if numbering == "nested" {
    labels.nested
  } else if numbering == "flat" {
    (..n) => str(n.pos().last()) + labels.suffix
  } else {
    numbering
  })
  show heading.where(level: 1): set heading(numbering: none) if numbering == "flat"

  // Long listings and tables may break across pages. A table caption goes on
  // top, where the reader looks first.
  show figure.where(kind: raw): set block(breakable: true)
  show figure.where(kind: table): set block(breakable: true)
  show figure.where(kind: table): set figure.caption(position: top)

  // References set like an IEEE list: one size smaller, left-aligned, with a
  // small gap between entries. Justified entries stretch and break URLs badly.
  show bibliography: set text(size: 0.9em)
  show bibliography: set par(justify: false, spacing: 1em)

  set page(
    header: grid(
      columns: (1fr, 1fr),
      row-gutter: 5pt,
      align: (left, right),
      image("logo.svg", height: 20pt), align(horizon, title),
      grid.cell(colspan: 2)[ #line(length: 100%, stroke: 0.5pt) ],
    ),
    footer: context [
      #line(length: 100%, stroke: 0.5pt)
      #date
      #h(1fr)
      Page #counter(page).display(labels.page, both: true)
    ],
  )

  align(center, text(17pt, title))
  align(center, text(15pt, subtitle))
  linebreak()

  if type(authors) == dictionary {
    // Handle single author case
    grid(
      columns: (1fr,),
      align: center,
      row-gutter: 24pt,
      [
        #authors.name \
        #authors.affiliation \
        #link("mailto:" + authors.email)
      ],
    )
  } else {
    // Handle multiple authors case
    let count = authors.len()
    let ncols = calc.min(count, 3)
    grid(
      columns: (1fr,) * ncols,
      align: center,
      row-gutter: 24pt,
      ..authors.map(author => [
        #author.name \
        #author.affiliation \
        #link("mailto:" + author.email)
      ])
    )
  }

  // The number is drawn by hand, since the rule only keeps the body. An
  // appendix reads "A: Title". The sticky block keeps a heading on the page of
  // what follows it, which bare content would not.
  show heading: it => block(sticky: true, above: 1.8em, below: 1.2em, context [
    #set par(leading: 2em, spacing: 1.5em)
    #if it.numbering == none {
      it.body
    } else if _in-appendix.get() and it.level == 2 {
      [#counter(heading).display(it.numbering)#labels.colon#it.body]
    } else {
      [#counter(heading).display(it.numbering)#h(0.6em)#it.body]
    }
  ])

  v(1em)
  set align(left)

  // `outline` the parameter shadows `outline` the element, hence `std`.
  if outline {
    // A fixed indent, so that a wide number does not widen the number column
    // of every entry.
    std.outline(depth: outline-depth, indent: 1.5em)
    pagebreak()
  }

  content
}

/// Turn the rest of the document into appendices. Use it as `#show: appendix`
/// after the references. It starts a page with an unnumbered "Appendices"
/// heading ("Annexes" in French), and each appendix is then a level-2 heading:
/// "A: Title" in English, "I : Titre" in French. A reference to one reads
/// "Appendix A" or "annexe I". Its subsections are numbered A.1, A.2 (I.1,
/// I.2).
#let appendix(body) = context {
  let labels = report-labels.at(text.lang, default: report-labels.en)
  pagebreak(weak: true)
  // Explicitly unnumbered: with "nested", a level-1 heading would otherwise
  // take the next section number.
  heading(level: 1, numbering: none, labels.appendices)
  _in-appendix.update(true)
  counter(heading).update(0)
  set heading(
    numbering: (..nums) => {
      let n = nums.pos()
      if n.len() <= 2 {
        std.numbering(labels.appendix-numbering, n.last())
      } else {
        std.numbering(labels.appendix-numbering + ".1", ..n.slice(1))
      }
    },
    supplement: labels.appendix,
  )
  body
}

/// Console capture at a fixed scale, so the text of every capture has the same
/// size. A capture wider than the page shrinks to fit. The image is built by
/// the report, since a path given to the package would resolve inside it:
/// `#shot(image("assets/capture.pdf"))`.
///
/// - img (content): an `image` with no width or height set.
/// - k (float): scale applied to the natural size of the image.
#let shot(img, k: 0.8) = layout(size => {
  let natural = measure(img)
  set image(width: calc.min(natural.width * k, size.width))
  img
})
