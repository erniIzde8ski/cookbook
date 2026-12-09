#import "../palette.typ": *
#let Label = label

#let INGREDIENTS_PANEL_COLOR = luma(90%)
#let INFO_PANEL_COLOR = baby-blue.darken(12%)

#let _recipe(
  title,
  label,
  description,
  ingredients,
  yield,
  steps,
  refs,
) = {
  show regex("^.+:$"): text.with(weight: "semibold")
  let box = box.with(stroke: 0.05em + gray, inset: 0.5em, radius: 0.5em)

  if title != none [
    #title #label
  ]

  if description != none {
    set par(first-line-indent: (all: true, amount: 1.5em))
    description
    v(0.5em)
  }

  let info-panel = if yield != none {
    show: align.with(right)
    show: box.with(width: 100%, fill: INFO_PANEL_COLOR)
    show: smallcaps
    set text(
      font: ("Ysabeau", "Source Sans 3", "Bitstream Vera Sans"),
      tracking: 0.06em,
    )
    text(fill: red.lighten(95%), weight: 900)[YIELD:~~]
    yield
  }

  let left = if ingredients != none {
    box(width: 100%, fill: INGREDIENTS_PANEL_COLOR, {
      show list: it => it + v(0.5em)
      set text(size: 0.95em)
      ingredients
    })
  }

  let right = {
    steps

    if refs != none {
      [== References]
      if type(refs) == array {
        for lbl in refs {
          parbreak()
          if str(lbl).starts-with("R_") {
            ref(lbl)
          } else {
            cite(lbl, form: "full")
          }
        }
      } else {
        refs
      }
    }
  }

  context {
    let small-page = {
      // The screen area of iPad Minis are just over 200cm²,
      // whereas letter-sized paper is 603cm², and a4-sized
      // paper is 623cm².
      let screen-area = page.width.cm() * page.height.cm()
      screen-area < 300
    }

    if small-page {
      info-panel
      left
      right
    } else {
      let left = {
        if info-panel != none {
          v(0.5em)
        }
        left
      }
      let right = {
        info-panel
        right
      }

      let columns = ((1fr, left), (2fr, right)).filter(c => c.at(1) != none)
      if columns.len() > 0 {
        let weights = columns.map(it => it.at(0))
        let cells = columns.map(it => it.at(1))
        grid(..cells, columns: weights, gutter: 0.1fr, inset: 0pt)
      }
    }
  }
}

#let Recipe(
  title: none,
  label: none,
  description: none,
  yield: none,
  refs: none,
  ..args,
) = {
  let pos = args.pos().rev()

  let _label = label
  let label = none
  for labelable in (_label, title) {
    if type(labelable) == str {
      label = Label(
        "R_" + lower(labelable).replace(" ", "-").replace(regex("[^a-zA-Z_-]"), ""),
      )
      break
    } else if type(labelable) == Label {
      label = labelable
      break
    }
  }
  if type(title) == str {
    // see: https://forum.typst.app/t/label-b-occurs-multiple-times-in-the-document-when-including-outline/7531
    title = [= #title]
  }

  let ingredients = pos.remove(pos.len() - 1, default: none)
  let steps = pos.remove(pos.len() - 1, default: none)

  if type(yield) in (int, float, decimal) {
    yield = fmt("{} serving{}", yield, if yield == 1 { "" } else { "s" })
  }

  if type(refs) == Label {
    refs = (refs,)
  }

  _recipe(title, label, description, ingredients, yield, steps, refs)
}
