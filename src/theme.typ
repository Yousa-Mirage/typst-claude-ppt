// Fixed Claude light palette, translated from the personal Typora theme.
#let colors = (
  background: rgb("faf9f5"),
  surface: rgb("f0eee6"),
  raised: rgb("fdfcf9"),
  ink: rgb("141413"),
  muted: rgb("3d3d3a"),
  faint: rgb("73726c"),
  border: rgb("1f1e1d").transparentize(85%),
  accent: rgb("d97757"),
  code: rgb("8a2424"),
)

#let families = (
  serif: ("AnthropicSerif", "Source Han Serif SC"),
  sans: ("AnthropicSans", "Source Han Sans SC"),
  mono: ("AnthropicMono", "Source Han Serif SC"),
)
#let cjk-langs = ("zh", "ja", "ko")

// CJK text keeps punctuation shared with Latin, such as “”, in the CJK face, but
// apostrophes stay with the surrounding Latin letters. Other languages set every
// character the Latin face covers in that face.
#let font-chain(kind, lang) = {
  let (latin, cjk) = families.at(kind)
  if lang in cjk-langs {
    ((name: latin, covers: "latin-in-cjk"), (name: latin, covers: regex("['‘’]")), cjk)
  } else {
    (latin, cjk)
  }
}

#let dimensions = (
  height: 10.5cm,
  margin: (x: 0.8cm, top: 2.2cm, bottom: 0.9cm),
  cover-top: 0.7cm,
  header-height: 1.4cm,
  header-ascent: 0.1cm,
  footer-descent: 0.4cm,
)
#let content-height = dimensions.height - dimensions.margin.top - dimensions.margin.bottom

// Components are evaluated before slides; resolve their accent color during layout.
#let accent-color = state("claude-ppt-accent-color", colors.accent)

#let theme(body, accent: true, lang: "zh", region: none) = {
  let highlight = if accent { colors.accent } else { colors.ink }
  let link-color = if accent { colors.accent.darken(20%) } else { colors.ink }
  set text(font: font-chain("serif", lang), size: 12pt, fill: colors.ink, lang: lang, region: region)
  set par(leading: 0.65em, spacing: 1em, justify: false)
  show heading: set text(weight: "regular")
  set math.equation(numbering: none)
  show math.equation: set text(font: ("Libertinus Math", "New Computer Modern Math", "Source Han Serif SC"))

  set raw(theme: "../assets/claude.tmTheme")

  let item-spacing = 0.9em
  set list(
    indent: 0.15em,
    body-indent: 0.65em,
    spacing: item-spacing,
    marker: depth => text(fill: highlight, if depth == 0 { [•] } else { [◦] }),
  )
  set enum(
    indent: 0pt,
    body-indent: 0.65em,
    spacing: item-spacing,
    numbering: (..nums) => text(fill: highlight, numbering("1.", ..nums)),
  )
  set terms(spacing: 0.65em)

  show raw: set text(font: font-chain("mono", lang))
  show raw.where(block: false): it => box(
    fill: colors.surface,
    radius: 2pt,
    inset: (x: 3pt, y: 1pt),
    text(fill: colors.code, it),
  )
  show raw.where(block: true): it => block(
    width: 100%,
    fill: colors.raised,
    stroke: 0.5pt + colors.border,
    radius: 6pt,
    inset: 10pt,
    breakable: true,
  )[
    #set par(leading: 0.5em)
    #show raw: set text(size: 11pt)
    #show raw.line: line => {
      show regex("\\S{24,}"): token => token.text.clusters().join(sym.zws)
      line.body
    }
    #it
  ]

  set quote(block: true)
  show quote.where(block: true): it => block(
    width: 100%,
    fill: colors.surface,
    inset: (left: 12pt, y: 12pt),
    stroke: (left: 2pt + highlight),
  )[
    #set text(fill: colors.muted)
    #it
  ]

  set table(
    inset: (x: 8pt, y: 6pt),
    stroke: (x: none, y: 0.5pt + colors.border),
    align: left + horizon,
    fill: (x, y) => if y == 0 { colors.surface },
  )
  show table: set text(size: 10.5pt)
  show table: it => align(center, it)
  // Preserve column alignment while centering cells vertically, including Pandoc tables.
  set table.cell(align: horizon)
  // Replacing a cell body requires keeping its resolved inset.
  show table.cell.where(y: 0): it => pad(..it.inset, align(center + horizon, it.body))
  show table.header: set text(font: font-chain("sans", lang), weight: "bold")
  show table.cell.where(y: 0): set text(font: font-chain("sans", lang), weight: "bold")

  set figure(gap: 7pt)
  show figure.caption: set text(font: font-chain("sans", lang), size: 9pt, fill: colors.muted)
  show link: it => {
    if type(it.dest) == str {
      underline(stroke: 0.6pt + link-color, offset: 2pt, text(fill: link-color, it))
    } else {
      it
    }
  }
  body
}
