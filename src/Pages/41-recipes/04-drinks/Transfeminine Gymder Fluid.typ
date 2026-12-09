#import "/prelude.typ": *
#import "/config.typ": debug-mode, release-mode


#let dezlomek(it) = {
  if type(it) == dictionary and ("numerator", "denominator").all(key => key in it) {
    return it.numerator / it.denominator
  } else {
    return it
  }
}


#let smartround-grams(m, strength: auto) = {
  let smartround = smartround
  if strength != auto {
    smartround = smartround.with(strength: strength)
  }
  let m = dezlomek(m)
  if m < 1.0 { [#smartround(m * 1000);mg] } else if m < 2500 {
    [#smartround(m);g]
  } else [#smartround(m / 1000);kg]
}


#let recipe(
  sugar-form: "table sugar",
  sugar-free: auto,
  serving-volume: none,
  variant-suffix: none,
  min-servings: 120,
) = {
  let is-default = variant-suffix == none

  sugar-form = ("sucrose": "table sugar", "sugar": "table sugar").at(
    lower(sugar-form),
    default: sugar-form,
  )

  if sugar-free == auto {
    sugar-free = sugar-form not in ("table sugar", "fructose", "glucose")
  }

  let S = {
    let Z = Zlomek

    let Substance(
      element,
      raw-form,
      elem-mg-per-fluid-mℓ,
      elem-mg-per-raw-mg,
      include-footnote: debug-mode,
      product: none,
      container-mass: none,
    ) = {
      let container-mass = if container-mass != none {
        Z.new(container-mass)
      }

      // element (g) / fluid (ℓ)
      let elem-water-ratio = Z.new(elem-mg-per-fluid-mℓ)
      // element (g) versus its raw form (g)
      let elem-raw-ratio = Z.new(elem-mg-per-raw-mg)

      // Raw element (g) / fluid (ℓ)
      let raw-grams-per-liter = Z.div(elem-water-ratio, elem-raw-ratio)
      // Raw element (mg) / fluid (ℓ)
      let raw-mg-per-liter = Z.mult(raw-grams-per-liter, 1000)

      let explainer = if include-footnote {
        let elem-per-liter = smartround-grams(elem-water-ratio)
        let raw-per-liter = smartround-grams(raw-grams-per-liter)
        let elem-per-raw-gram = smartround-grams(elem-raw-ratio)
        fn({
          [This makes for about #elem-per-liter of #element (#raw-per-liter raw substance)
            per liter, assuming roughly #elem-per-raw-gram of #element per gram of
            #raw-form.]
          if product != none [\ Referenced product: #product]
        })
      }
      let display = [#raw-form#explainer]

      (
        raw: (
          name: raw-form,
          grams-per-liter: raw-grams-per-liter,
          mg-per-liter: raw-mg-per-liter,
        ),
        container-mass: container-mass,
        display: display,
      )
    }

    (
      Substance("sodium", "table salt", (430, 625), (393, 1000)),
      Substance(
        "magnesium",
        "lemon-flavored magnesium diglycinate",
        (30, 625),
        (250, 4500),
        product: link(
          "https://www.walgreens.com/store/c/walgreens-magnesium-glycinate-powder-lemon/ID=300455406-product",
        )[Walgreens Magnesium Glycinate Powder Lemon],
        container-mass: 227,
      ),
      Substance(
        "calcium",
        "calcium citrate",
        (50, 625),
        (500 * 18, 25950),
        product: [#link(
            "https://www.walgreens.com/store/c/walgreens-calcium-citrate-500-mg-tablets-(100-days)/ID=300437334-product",
          )[Walgreens Calcium Citrate 500 mg Tablets], crushed into powder with their
          #link(
            "https://www.walgreens.com/store/c/walgreens-pill-crusher/ID=prod6328102-product",
          )[pill crusher]. Each pill weighs about 1.44 grams.],
        container-mass: 200 * 1.44,
      ),
      Substance(
        "glucose-equivalent sweetness",
        sugar-form,
        // we want 31 grams of sugar in this shit lmfao
        // honestly we could pro8a8ly have a little more too;
        // Electrolit has stevia, and it is noticeably sweeter
        (31 * 1000, 625),
        (
          // TIL table sugar is sucrose, and it's sweeter than glucose
          // This num8er is a wild estimate; real ranges that I don't understand are different
          "table sugar": (150, 100),
          "sucralose": (600, 1),
        ).at(sugar-form),
        container-mass: 2500,
      ),
    ).sorted(key: s => -dezlomek(s.raw.grams-per-liter))
  }

  let SERVINGS = {
    // "container-mass": the total mass of ingredients in each container I buy.
    // In other words, its a bottleneck.

    let servings-per-container = S
      .filter(it => it.container-mass != none)
      .map(it => Zlomek.div(it.container-mass, it.raw.grams-per-liter))
      .map(dezlomek)
      .reduce(calc.min)

    calc.max(min-servings, servings-per-container)
  }

  let grams-per-serving = {
    let z = S.map(it => it.raw.grams-per-liter).reduce(Zlomek.add)
    dezlomek(z)
  }

  Recipe(
    title: {
      if release-mode {
        "The Energy Drink"
      } else {
        "Transfeminine Gymder Fluid"
      }
      if variant-suffix != none {
        " "
        variant-suffix
      }
    },
    description: [A potassium-prudent#if sugar-free [, sugar-sparing] energy drink
      formulation. Inspired by Electrolit, Green Apple flavor.],
    yield: [#smartround(SERVINGS) liters (#smartround-grams(grams-per-serving * SERVINGS)
      dry mix)],
    for subst in S {
      let (display, mass-g-per-liter) = (subst.display, subst.raw.grams-per-liter)
      let mass-g = mass-g-per-liter.numerator / mass-g-per-liter.denominator
      mass-g *= SERVINGS
      [- #smartround-grams(mass-g, strength: 3) #display]
    },
  )[
    + BLEND powderized ingredients together.
    + SIFT into storage container.
    + SHAKE well.
    + ADD #smartround(grams-per-serving)g #if serving-volume != none [(#serving-volume)]
      of powder per 1L of water.
  ]

  let trivia-section = {
    if debug-mode and is-default [
      Transgender women often take the anti-androgen spironolactone, which also acts as a
      potassium-preserving diuretic. Essentially, electrolytes go into body, potassium
      stays in, everything else gets flushed out. For gymgoers, an energy drink that does
      not feature potassium may thus prove helpful.
    ]

    let sucralose = S.find(s => s.raw.name == "sucralose")
    if sucralose != none [
      #let round(x) = round-sig(x, 4)
      #let safetyLimit = 15
      #let sucraloseMilligrams = dezlomek(sucralose.raw.mg-per-liter)
      #let roundedMilligrams = round(sucraloseMilligrams)
      #let weightEstimate = 60
      #let safetyEstimate = weightEstimate * safetyLimit / sucraloseMilligrams

      Because we use sucralose in place of sugar, there are safety limits. At time of
      writing, we call for \~#round(sucraloseMilligrams) milligrams of sucralose per liter
      of fluid, and the EFSA & the FDA advise that individuals consume no more than
      #safetyLimit milligrams of sucralose per kilogram of body weight per day. That is to
      say, if you weigh #weightEstimate kilograms, you should consume no more than
      $(weightEstimate times safetyLimit)/roundedMilligrams
      = round(safetyEstimate)#[~] frac("L", "day", style: "skewed")$
      of this stuff a day on average.

      #if release-mode [
        Neither this recipe nor any claims made herein have been reviewed by the FDA or
        any other health organizations; you prepare this product at your own risk.
      ]
    ]

    if debug-mode and not is-default [
      See @R_transfeminine-gymder-fluid for more details.
    ]
  }

  if is-truthy(trivia-section) {
    [== Trivia]
    trivia-section
  }
}

#recipe()
