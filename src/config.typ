#let _I = sys.inputs

#let release-mode = {
  let val = _I.at("mode", default: "debug")
  if val == "release" {
    true
  } else if val == "debug" {
    false
  } else {
    panic(
      `input argument 'mode' must be either "debug" or "release"; received "`.text
        + val
        + "\"",
    )
  }
}
#let debug-mode = not release-mode

#let author = {
  import "std/Pronoun.typ"
  let M = (
    forename: if release-mode { "Ernie" } else { "Erni" },
    surname: "Izdebski",
    pronouns: if release-mode { Pronoun.N_f } else { Pronoun.F },
  )
  M.full-name = M.forename + " " + M.surname
  M
}
#let title = "Cookbook 2"
