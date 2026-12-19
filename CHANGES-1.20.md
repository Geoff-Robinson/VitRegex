# VitRegex 1.20 - 20 December 2026

A bugfix release with stricter checking of patterns. Every fix has tests: the suite now has 1,637 tests (200 new).

## Searching and replacing

- A match that has to hold many positions at once no longer goes wrong. `.*\R+` on a line of 128 characters or
  more, or `c{200}(?:ab)++` on 200 c's and `ab`, gave the wrong end of the match. The list of positions now grows
  in one step to the size it needs.
- `maxFlowSteps` is counted at each place in the text, not over the whole search. Before, a long text could use
  up the limit early and miss a later match: `(a|ab)+c` did not find the `abc` after 50,000 times `ab `. Once one
  place passes the limit, the rest of that search matches repeated groups as in 1.18, as before.
- A search no longer reports a match it reached while the recursion limit stood. When the body of a negative
  lookahead or lookbehind reached `maxRecursionDepth` it was taken as not matching, so a search could return a
  match that is not one. Now the search gives no match, and `recursionExceeded` and `lastError` say why.
- A group with an exact count, as `(?:ab){2000}`, is matched one repetition at a time when it reaches
  `maxRecursionDepth`, as `*`, `+` and `{n,m}` already were. Before, it gave no match.
- The case tables that every VitRegex object shares were filled by the first object made, so two threads making
  their first objects at the same moment could both fill them. They are now filled once when the program starts,
  before any thread can make a VitRegex object.
- In a code page where Windows lowers two letters of one case set to different letters, a literal without regard to
  case, a class holding it and the first-character shortcut could disagree on what matches. They now use one case key
  for every character of a set. In Windows-1252 nothing changes.
- `matchAll()` asked for a group, and `split()`, no longer go one place too far after a match that ends with `\K`:
  `(f)oo\K` on `foofoo` gives group 1 twice, and `split()` of `ooo` at `o\K` gives `o`, `o`, `o` and an empty part.
- `matchAll()`, `split()` and `replace()` no longer take one empty match twice after a `\K`: `o?\K` on `xo` gives
  two matches, and `replace()` with `-` gives `-xo-`.

## Patterns that did not match and now do

- A quantifier on a backreference repeats the captured text: `(a)\1*b` matches `ab`, and `(a)\1{2}b` matches
  `aaab`. The lazy and possessive forms work too. Before, the quantifier was ignored.
- A lookbehind that holds a backreference, as in `(ab)(?<=\1)c`, matches.
- `(?:a|ab){2}(?:x)*c` matches `aabc`: a counted group followed by a repeated group keeps count of its repetitions.
- An empty alternative goes on to the next alternative when the rest of the pattern fails: `(|a)b` and `x(?:|y)z`.
- A pattern that starts with a group in which nothing takes a character, as `()b` or `(\b)a`, finds its match.

## Patterns that matched the wrong text

- `a|{0}b` and `({3}a)`: a counted quantifier straight after an opening bracket or a `|` is plain text. Before,
  it removed the bracket or the `|` and the pattern ran as a different one.
- Inside a lookbehind, `\b`, `\B`, `$`, `\z` and `\Z` look at the character that really follows. Before, they
  took the end of the lookbehind for the end of the text, so `(?<=foo\b)bar` matched `foobar`.
- A group inside a lookahead or lookbehind keeps nothing when the lookaround is refused or what follows it fails:
  `(?=(a))ab|c` on `ac` gives the match `c` with group 1 empty.
- A `\K` inside an atomic group, or inside a group matched one repetition at a time, no longer moves the start of
  the match when that repetition is given up: `(?>a\K)?ab` on `ab` finds `ab`.
- A group inside an atomic group, or inside a possessive or repeated group, no longer keeps the text of a
  repetition that was given up: `(?>(a|b))*b` on `ab` gives group 1 `a`, and `(?:(?>(a))x|ab)` on `ab` gives
  group 1 empty.
- An optional group reached again in a repetition keeps what it captured when that last repetition is given up:
  `(?:(\d+)?,)+` on `1,2,x` gives group 1 `2`.

## Reading the pattern

- A class range may start with an escape and end with an escaped character: `[\x20-\/]` and `[\t-\\]` are
  ranges. `\b` and `\0` can end such a range too. Before, these were read as three single characters.
- An escaped character in a class is that character, as in PCRE: `[\\/]` matches `\` and `/`. Before, an escaped
  backslash that was not the last character in the class took the character after it as an escape of its own.
- `[[:^digit:]]` is any character but a digit: a `^` after the colon negates a POSIX name, as in PCRE and Perl.
- `\k<name>` may name a group that opens later in the pattern, as in PCRE2 and .NET: `(?:\k<n>b|(?<n>a))+` matches
  `aab`. It was a compile error.
- In a class, `\H` and `\V` are the negated sets, as `\D`, `\W` and `\S` are: `[\H]` matches any character
  but a space, a tab or a no-break space. Before, they were the letters H and V.
- A blank between two digits in braces is plain text, as in PCRE2: `a{1 2}` matches the text `a{1 2}`. Before,
  it was read as a quantifier. Blanks next to a brace or the comma are still allowed: `a{1, 2}`.

## Now refused at compile time

These compiled before, into a pattern that could never match or into a different pattern, without a message:

- a quantifier on a position (`^ $ \b \B \A \z \Z \G \K`), as in `\b+`
- a comment `(?#` with no closing `)`
- `\k<name` with no closing `>`, and `\k<>` with no name
- one name given to two groups, unless the two are in different alternatives: `(?<n>a|b)(?<n>c)` was accepted
  whenever a `|` stood anywhere before the second group
- a .NET balancing group, `(?<name-other>...)` or `(?<-other>...)`, which was compiled as an ordinary group
  called `name-other`
- a POSIX name that holds anything but letters, as in `[[:al1:]]`
- a quantifier straight after a quantifier, as in `a**`, `a{2}*` or `a{2}{3}` (the second replaced the first)
- a quantifier on a lookahead or lookbehind, as in `(?=a)?` or `(?<=a){2}`, and `{0}` on one (see below)
- `\R`, `\N`, `\B`, `\A`, `\Z`, `\z`, `\K` and `\G` inside a class, which have no meaning there
- a group name that holds anything but letters, digits and `_` (see below)

## New

- Property `flowStepsExceeded`: TRUE after a search that passed `maxFlowSteps` at one place, so a caller can tell that
  a match may have been missed (`lastError` says so too). After `matchAll`, `split` and `replace`, this flag and
  `recursionExceeded` tell what any of their searches met, not only the last.

## Code

- The source has been tidied by VitTransform's default rules: a search for one character uses `findByte`, a test of one character against
  several values is a `CASE`, locals that are always set before they are read are `AUTO`, and the comments line
  up. No method does anything different, and the recursion depth the stack allows is the same.
- About 80 lines that could never run are removed: an extra-repetitions phase in the closing bracket for `{n,}`
  and `{n,m}`, which another part of the matcher handles. A stray label that did nothing is removed too.

## A change to check in your own code

- A group name may hold only letters, digits and `_`, as in PCRE, .NET and JavaScript. A name such as
  `(?<a.b>x)` or `(?<my name>x)`, and a `\k<name>` backreference with such a name, is now a compile error.
  Rename the group, for example to `(?<a_b>x)`.
- In a class, `[\\n]` now means a backslash or an `n`; it was a line feed. `[\\/]` now also matches a backslash.
- A group that takes no part in a later repetition keeps what it captured in an earlier one, as in PCRE2:
  `(?:(a)?b)+` on `abb` gives group 1 `a`. 1.19 gave nothing.
- A quantifier on a lookahead or lookbehind is a compile error. It used to be ignored: `(?=a)?b` did not match
  `b`, because the lookahead stayed required. A lookaround matches no characters, so it cannot be repeated.
- The patterns listed under "Now refused at compile time" no longer compile. Check the result of the compile
  where a pattern comes from a user or a file.
