# HES-SO MSE report

A [Typst](https://typst.app) template for course reports in the HES-SO Master
of Science in Engineering program. It lays out a title block, a running header
with the MSE logo, and a footer carrying the date and the page count.

## Starting a report

```bash
typst init @local/mse-report:1.2.0 my-report
cd my-report && just build
```

That gives you `report.typ`, a complete working example, a `refs.bib` for its
references, a `justfile` and an empty `assets/` folder for images and other
files the report pulls in. The layout and the logo are resolved from the
package, so there is nothing else to copy.

If the repository is not yet installed as Typst's `@local` namespace, run `just`
at the root of this repository first.

A report can equally be a lone `.typ` file anywhere on disk:

```typst
#import "@local/mse-report:1.2.0": *

#show: conf.with(
  title: [Analyse d'un ordonnanceur temps réel],
  subtitle: [Systèmes embarqués avancés],
  date: datetime.today().display("[day].[month].[year]"),
  lang: "fr",
  authors: (
    name: "…",
    affiliation: "HES-SO Master",
    email: "…@master.hes-so.ch",
  ),
)
```

## `#conf`

| Parameter       | Use                                                         |
| --------------- | ----------------------------------------------------------- |
| `title`         | document title, also shown in the running header            |
| `subtitle`      | line under the title                                        |
| `date`          | printed in the footer                                       |
| `authors`       | one dictionary, or an array of them for several authors     |
| `lang`          | `"fr"` (default) or `"en"`                                  |
| `outline`       | table of contents after the title block (default `true`)    |
| `outline-depth` | deepest heading level listed (default `2`)                  |
| `numbering`     | `"nested"`, `"flat"`, a numbering pattern, or `none` (default) |

An author is a dictionary of `name`, `affiliation` and `email`. A single one is
centered; several are laid out in up to three columns.

The table of contents is followed by a page break, so the report starts on page
2. Headings stay on the page of what follows them, and table captions sit above
the table.

## Numbering

Headings carry only their title, and the template numbers them in the style of
the language:

- `"nested"` numbers sections and subsections: `1`, `1.1` in English, `1.`,
  `1.1.` in French.
- `"flat"` leaves level-1 headings unnumbered and numbers level-2 headings
  straight through the document: `1`, `2`, `3` in English, `1.`, `2.`, `3.` in
  French. It fits a handout whose questions run on across its parts, with the
  parts as level-1 headings that carry their own name or letter.
- Any other value is a Typst numbering pattern or function, used as is.

## Report structure

The example `report.typ` follows the expected order of a course report:

1. Table of contents.
2. Introduction.
3. Content.
4. AI usage acknowledgment, when the course or the school asks for it.
5. Conclusion.
6. References.
7. Appendices.

## References

Every source is an entry of `refs.bib` (BibLaTeX, which both Typst and Zotero
read), cited with `@key` in the text. Under its own heading,
`#bibliography("refs.bib", title: none, style: "ieee")` prints the cited
entries. The template sets them like an IEEE list: one size smaller,
left-aligned, with a small gap between entries.

## Appendices

`#show: appendix` after the references starts a page with an unnumbered
"Appendices" heading ("Annexes" in French). Each appendix is then a level-2
heading (`== Title`): "A: Title" in English, "I : Titre" in French, in the text
and the table of contents. A reference to one reads "Appendix A" or "annexe I".
Its subsections are numbered A.1, A.2 (I.1, I.2).

## Console captures

`#shot(image("assets/capture.pdf"))` scales a capture to 0.8 times its natural
size (`k:` changes it), so that every console capture has the same text size.
A capture wider than the page shrinks to fit. The image is built in the report,
since a path handed to the package would resolve inside the package.

## Tasks

The `justfile` of a new report has three recipes:

- `just build` compiles the report.
- `just watch` recompiles it on every change.
- `just pages` compiles it and prints the last line above the footer of every
  page, to spot a heading or a caption stranded at the bottom of a page. It
  needs `pdfinfo` and `pdftotext` (poppler).

Add a recipe as soon as a task repeats.

## Language

`lang: "fr"` (the default) or `"en"` sets the language Typst itself works in, so
hyphenation, quotation marks and Typst's own supplements follow it: a figure
caption reads `Tableau 1` in French and `Table 1` in English. It also picks the
page footer (`Page 1 sur 2` against `Page 1 of 2`), the numbering style and the
appendix strings. Any other value fails the build rather than quietly leaving
the document in the wrong language.

## Maintaining the template

`template/` is what `typst init` copies; it is generated, never edited by hand.
After changing `report.typ`, `refs.bib` or `project.just` in this folder, run:

```bash
just
```

That is all the `justfile` here does. It is maintainer tooling for this
repository; `project.just` becomes the `justfile` of each new report.
