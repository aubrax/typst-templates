# HES-SO MSE report

A [Typst](https://typst.app) template for course reports in the HES-SO Master
of Science in Engineering program. It lays out a title block, a running header
with the MSE logo, and a footer carrying the date and the page count.

## Starting a report

```bash
typst init @local/mse-report:1.1.0 my-report
cd my-report && typst compile report.typ
```

That gives you `report.typ`, a complete working example, and an empty `assets/`
folder for images and other files the report pulls in. The layout and the logo
are resolved from the package, so there is nothing else to copy.

If the repository is not yet installed as Typst's `@local` namespace, run `just`
at the root of this repository first.

A report can equally be a lone `.typ` file anywhere on disk:

```typst
#import "@local/mse-report:1.1.0": *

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

| Parameter   | Use                                                        |
| ----------- | ---------------------------------------------------------- |
| `title`     | document title, also shown in the running header           |
| `subtitle`  | line under the title                                       |
| `date`      | printed in the footer                                      |
| `authors`   | one dictionary, or an array of them for several authors    |
| `lang`      | `"fr"` (default) or `"en"`                                 |
| `outline`   | table of contents after the title block (default `true`)   |
| `outline-depth` | deepest heading level listed (default `2`)             |
| `numbering` | heading numbering pattern, such as `"1.1"` (default `none`) |

An author is a dictionary of `name`, `affiliation` and `email`. A single one is
centered; several are laid out in up to three columns.

The table of contents is followed by a page break, so the report starts on page
2. Headings stay on the page of what follows them, and table captions sit above
the table.

## Report structure

The example `report.typ` follows the expected order of a course report:

1. Table of contents.
2. Introduction.
3. Content.
4. AI usage acknowledgment.
5. Conclusion.
6. References.
7. Appendices.

## Appendices

`#show: appendix` turns every following level-1 heading into a lettered
appendix: "Appendix A: Title" in English, "Annexe A : Titre" in French, in the
text, the table of contents and the references to it. Subsections are numbered
A.1, A.2, and a reference to one reads "A.1". Place it after the references.

## Console captures

`#shot(image("assets/capture.pdf"))` scales a capture to 0.8 times its natural
size (`k:` changes it), so that every console capture has the same text size.
A capture wider than the page shrinks to fit. The image is built in the report,
since a path handed to the package would resolve inside the package.

## Language

`lang: "fr"` (the default) or `"en"` sets the language Typst itself works in, so
hyphenation, quotation marks and Typst's own supplements follow it: a figure
caption reads `Tableau 1` in French and `Table 1` in English. It also picks the
page footer, `Page 1 sur 2` against `Page 1 of 2`. Any other value fails the
build rather than quietly leaving the document in the wrong language.

## Maintaining the template

`template/` is what `typst init` copies; it is generated, never edited by hand.
After changing `report.typ` in this folder, run:

```bash
just
```

That is all the `justfile` here does. It is maintainer tooling for this
repository; a report itself needs nothing but `typst`.
