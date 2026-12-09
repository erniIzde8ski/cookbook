#let new(
  subjective,
  objective,
  reflexive,
  possessive-pronoun,
  possessive-determiner,
  plural: false,
) = (
  subjective: subjective,
  objective: objective,
  reflexive: reflexive,
  possessive: possessive-pronoun,
  determiner: possessive-determiner,
  plural: plural,
)

#let F = new("she", "her", "herself", "hers", "her")
#let M = new("he", "him", "hisself", "his", "his")
#let N = new("it", "it", "itself", "its", "its")
#let N_i = new("they", "them", "themself", "theirs", "their")
#let N_f = new("one", "one", "oneself", none, "one's")
#let P = new("they", "them", "themselves", "theirs", "their", plural: true)
