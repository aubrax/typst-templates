// HES-SO MSE course report.
//
// Pick the language with the `lang` parameter of `#conf`. It sets the text
// language Typst itself works in, which drives hyphenation, quotation marks and
// its own supplements (`Tableau`/`Table`, `Figure`), and it picks the fixed
// strings below.

// Fixed strings, one table per language the template can be set to.
#let report-labels = (
  fr: (page: "1 sur 1", appendix: "Annexe", colon: " : "),
  en: (page: "1 of 1", appendix: "Appendix", colon: ": "),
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
/// - lang (str): "fr" or "en"; sets the text language and the fixed strings.
/// - outline (bool): set a table of contents after the title block, followed
///   by a page break.
/// - outline-depth (int, none): deepest heading level it lists.
/// - numbering (str, none): heading numbering pattern, such as "1.1".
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
  set heading(numbering: numbering)

  // Long listings and tables may break across pages. A table caption goes on
  // top, where the reader looks first.
  show figure.where(kind: raw): set block(breakable: true)
  show figure.where(kind: table): set block(breakable: true)
  show figure.where(kind: table): set figure.caption(position: top)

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
  // appendix reads "Appendix A: Title". The sticky block keeps a heading on the
  // page of what follows it, which bare content would not.
  show heading: it => block(sticky: true, above: 1.8em, below: 1.2em, context [
    #set par(leading: 2em, spacing: 1.5em)
    #if it.numbering == none {
      it.body
    } else if _in-appendix.get() and it.level == 1 {
      [#counter(heading).display(it.numbering)#labels.colon#it.body]
    } else {
      [#counter(heading).display(it.numbering)#h(0.6em)#it.body]
    }
  ])

  v(1em)
  set align(left)

  // `outline` the parameter shadows `outline` the element, hence `std`.
  if outline {
    // A fixed indent: with `auto`, the wide "Appendix A" prefix would widen
    // the number column of every entry.
    std.outline(depth: outline-depth, indent: 1.5em)
    pagebreak()
  }

  content
}

/// Turn the rest of the document into appendices, lettered A, B, C. Use it as
/// `#show: appendix` after the references. Level-1 headings read "Appendix A"
/// in English and "Annexe A" in French, in the text, the outline and the
/// references to them. Subsections are numbered A.1, A.2.
#let appendix(body) = {
  _in-appendix.update(true)
  counter(heading).update(0)
  set heading(
    numbering: (..nums) => {
      let n = nums.pos()
      if n.len() == 1 {
        context [#report-labels.at(text.lang, default: report-labels.en).appendix #std.numbering("A", ..n)]
      } else {
        std.numbering("A.1", ..n)
      }
    },
    // The numbering already carries the word "Appendix".
    supplement: none,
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
