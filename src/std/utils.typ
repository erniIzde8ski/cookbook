/// Determines if an object appears to be an empty or zero-ish value.
///
/// - obj (any): object to check
/// -> bool: falsiness of the `obj`
#let is-falsy(obj) = (
  obj
    in (
      none,
      false,
      0,
      decimal("0"),
      0.0,
      float("NaN"),
      0%,
      "",
      (),
      (:),
      [],
      [ ],
    )
)


/// Determines if an object appears to be a non-empty & non-zero value.
///
/// - obj (any): object to check
/// -> bool: truthiness of the `obj`
#let is-truthy(obj) = not is-falsy(obj)


#let supports-numbering(it) = type(it) == content and it.func() != bibliography


#let has-numbering(it) = supports-numbering(it) and it.numbering != none

#assert(not has-numbering(none))
#assert(not has-numbering(heading(numbering: none)[foo]))
#heading(numbering: "1.")[foo].func()
#assert(has-numbering(heading(numbering: "1.")[foo]))


#import calc: round


#let round-sig(x, figs) = {
  if x == 0 { return x }
  let m = calc.floor(calc.log(calc.abs(x)))
  let d = figs - 1 - m
  calc.round(x, digits: d)
}
#assert(round-sig(1343, 2) == 1300)
#assert(round-sig(1.23, 2) == 1.2)

#let smartround(x, strength: 2) = {
  let n = strength
  if x > 1000 { n += 1 }
  round-sig(x, n)
}

#assert(smartround(134.3) == 130)
#assert(smartround(134.3, strength: 3) == 134)
