#import "theme.typ": accent-color, colors, dimensions, font-chain, theme

#let section-heading = heading.where(level: 1)
#let content-heading = heading.where(level: 2)

// Metadata and compact footers use textual content; the cover keeps markup.
#let space-elem = [ ].func()
#let plain(body) = {
  if type(body) == str {
    body
  } else if type(body) != content {
    ""
  } else if body.has("text") {
    body.text
  } else if body.has("children") {
    body.children.map(plain).sum(default: "")
  } else if body.has("body") {
    plain(body.body)
  } else if body.func() == smartquote {
    if body.at("double", default: true) { "\"" } else { "'" }
  } else if body.func() in (space-elem, linebreak, parbreak) {
    " "
  } else {
    ""
  }
}

// Sections number as `1`, topics under them as `1.1`; without sections, topics
// number as `1`. Deeper headings stay unnumbered. Numbering runs in context.
#let heading-numbering(..nums) = {
  let nums = nums.pos()
  if nums.len() == 1 {
    numbering("1", ..nums)
  } else if nums.len() == 2 {
    let (section, topic) = nums
    if section > 0 {
      numbering("1.1", section, topic)
    } else if query(section-heading).len() == 0 {
      numbering("1", topic)
    }
  }
}

#let compact-label(label, width) = context {
  let chars = label.clusters()
  if measure(label).width <= width {
    label
  } else {
    let low = 0
    let high = chars.len()
    while low < high {
      let middle = calc.ceil((low + high) / 2)
      if measure(chars.slice(0, middle).join() + "…").width <= width {
        low = middle
      } else {
        high = middle - 1
      }
    }
    chars.slice(0, low).join() + "…"
  }
}

// Interface words follow the deck language: Chinese for `zh`, English otherwise.
#let interface-words(lang) = if lang == "zh" {
  (contents: "目录", author-separator: "、")
} else {
  (contents: "Contents", author-separator: ", ")
}

#let page-footer(title, author-line) = context {
  set text(font: font-chain("sans", text.lang), size: 8pt, fill: colors.muted)
  let label = if author-line == "" { plain(title) } else { plain(title) + " | " + author-line }
  let label = label.trim().replace(regex("\\s+"), " ")
  grid(
    columns: (1fr, auto),
    column-gutter: 12pt,
    align: (left, right),
    layout(size => compact-label(label, size.width)), counter(page).display("1 / 1", both: true),
  )
}

#let header-label(body) = {
  set text(size: 19pt, weight: "regular")
  set par(leading: 0.25em)
  layout(size => {
    assert(
      measure(body, width: size.width).height <= dimensions.header-height,
      message: "slide title exceeds two lines; shorten the title",
    )
    block(height: dimensions.header-height, width: 100%)[
      #set align(left + top)
      #body
    ]
  })
}

#let numbered-title(it) = context {
  if it.numbering != none {
    // Continuation pages reuse the counter at the original heading's location.
    let prefix = numbering(it.numbering, ..counter(heading).at(it.location()))
    if prefix != none {
      prefix
      h(0.45em)
    }
  }
  it.body
}

#let running-title() = context {
  let current = here().page()
  let headings = query(section-heading.or(content-heading))
  let latest = headings.rev().find(it => it.location().page() <= current)
  if latest != none and latest.level == 2 {
    let start = latest.location().page()
    let next = headings.find(it => it.location().page() > start)
    let end = if next != none { next.location().page() - 1 } else { counter(page).final().first() }
    if end > start {
      let continuation = current - start + 1
      header-label(grid(
        columns: (1fr, auto),
        column-gutter: 14pt,
        align: (left + top, right + top),
        numbered-title(latest),
        text(font: font-chain("serif", text.lang), size: 14pt, fill: colors.faint, numbering("(I)", continuation)),
      ))
    } else {
      header-label(numbered-title(latest))
    }
  }
}

#let cover(title, subtitle, author-line, date, highlight) = {
  set page(header: none, footer: none, margin: (..dimensions.margin, top: dimensions.cover-top))
  block(height: 100%, width: 100%, breakable: false)[
    #v(1fr)
    #line(length: 22pt, stroke: 2pt + highlight)
    #v(12pt)
    #block(width: 100%)[
      #set par(leading: 0.28em)
      #text(size: 29pt, weight: "regular", title)
    ]
    #if subtitle != none and subtitle != "" {
      v(10pt)
      text(size: 13pt, fill: colors.muted, subtitle)
    }
    #v(1fr)
    #context text(font: font-chain("sans", text.lang), size: 9pt, fill: colors.muted)[
      #author-line
      #if author-line != "" and date != none {
        h(0.7em)
        [·]
        h(0.7em)
      }
      #if date != none { date }
    ]
  ]
}

#let section-slide(it, highlight) = {
  pagebreak(weak: true)
  set page(header: none)
  block(height: 100%, width: 100%, breakable: false)[
    #v(1fr)
    #set par(leading: 0.3em)
    #text(size: 27pt, weight: "regular", numbered-title(it))
    #v(14pt)
    #line(length: 22pt, stroke: 2pt + highlight)
    #v(1fr)
  ]
  pagebreak(weak: true)
}

#let contents(title) = context {
  let target = section-heading.and(heading.where(outlined: true))
  if query(target).len() > 0 {
    set page(header: header-label(title))
    show outline.entry: it => block(above: 0pt, below: 10pt, breakable: false)[
      #link(it.element.location())[
        #grid(
          columns: (1fr, auto),
          column-gutter: 12pt,
          numbered-title(it.element),
          text(font: font-chain("sans", text.lang), size: 9pt, fill: colors.faint, numbering(
            "1",
            ..counter(page).at(it.element.location()),
          )),
        )
      ]
    ]
    outline(title: none, target: target, indent: 0pt)
    pagebreak(weak: true)
  }
}

#let slides(
  body,
  title: none,
  subtitle: none,
  date: none,
  authors: (),
  ratio: 16 / 9,
  footer: true,
  toc: true,
  accent: true,
  lang: "zh",
  region: auto,
) = {
  assert(title != none and plain(title).trim() != "", message: "title must be non-empty text or content")
  assert(ratio in (16 / 9, 4 / 3), message: "ratio must be 16/9 or 4/3")
  assert(type(footer) == bool and type(toc) == bool, message: "footer and toc must be booleans")
  assert(type(accent) == bool, message: "accent must be a boolean")
  assert(type(lang) == str, message: "lang must be a language code string")
  let region = if region == auto { if lang == "zh" { "CN" } } else { region }
  let highlight = if accent { colors.accent } else { colors.ink }
  let authors = if authors == none { () } else if type(authors) == str { (authors,) } else { authors }
  assert(type(authors) == array, message: "authors must be a string or an array of strings")
  assert(authors.all(it => type(it) == str), message: "authors must contain only strings")
  let authors = authors.filter(it => it.trim() != "")
  let words = interface-words(lang)
  let author-line = if authors.len() > 0 { authors.join(words.author-separator) } else { "" }
  let displayed-date = if type(date) == datetime { date.display("[year]-[month]-[day]") } else { date }
  // Strings and content (as passed by Quarto) still yield PDF metadata when they hold an ISO date.
  let iso-date = plain(date).trim().match(regex("^(\\d{4})-(\\d{2})-(\\d{2})$"))
  let metadata-date = if type(date) == datetime {
    date
  } else if iso-date != none {
    let (year, month, day) = iso-date.captures.map(int)
    datetime(year: year, month: month, day: day)
  }

  set document(title: title, author: authors, date: metadata-date)
  show: theme.with(accent: accent, lang: lang, region: region)
  set heading(numbering: heading-numbering)
  set page(
    width: dimensions.height * ratio,
    height: dimensions.height,
    fill: colors.background,
    margin: dimensions.margin,
    header: running-title(),
    header-ascent: dimensions.header-ascent,
    footer: if footer { page-footer(title, author-line) },
    footer-descent: dimensions.footer-descent,
    numbering: none,
  )
  show section-heading: it => section-slide(it, highlight)
  show content-heading: {
    pagebreak(weak: true)
    // Give even an intentionally empty slide a page before the next heading.
    block(height: 0pt, above: 0pt, below: 0pt)
  }
  // Only sections and topics carry numbers; skip the gap an empty number leaves.
  show selector.or(..range(3, 7).map(level => heading.where(level: level))): set heading(numbering: none)
  show heading.where(level: 3): set text(size: 14pt)
  show heading.where(level: 4): set text(size: 12pt)
  // Bibliographies use content-slide headings and never advance heading numbers.
  show bibliography: set heading(offset: 1, numbering: none, outlined: false)

  accent-color.update(highlight)
  cover(title, subtitle, author-line, displayed-date, highlight)
  pagebreak(weak: true)
  if toc { contents(words.contents) }
  body
}
